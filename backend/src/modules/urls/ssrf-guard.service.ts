import dns from 'node:dns/promises';
import net from 'node:net';

export interface SsrfValidationResult {
  readonly allowed: boolean;
  readonly reason?: string;
  readonly normalizedUrl?: string;
  readonly hostname?: string;
  readonly resolvedIps?: readonly string[];
}

export type LookupAllFn = (hostname: string) => Promise<readonly string[]>;

const defaultLookup: LookupAllFn = async (hostname: string): Promise<readonly string[]> => {
  const records = await dns.lookup(hostname, { all: true, verbatim: true });
  return records.map((r) => r.address);
};

/**
 * Checks whether an IPv4 address belongs to loopback, private (RFC1918),
 * link-local/metadata, carrier-grade NAT, unspecified, or reserved space.
 */
function isBlockedIpv4(ip: string): boolean {
  const parts = ip.split('.').map((p) => Number.parseInt(p, 10));
  if (parts.length !== 4 || parts.some((n) => Number.isNaN(n) || n < 0 || n > 255)) {
    return true;
  }
  const [a = 0, b = 0] = parts;
  if (a === 0) return true; // 0.0.0.0/8 unspecified
  if (a === 10) return true; // 10.0.0.0/8 RFC1918
  if (a === 100 && b >= 64 && b <= 127) return true; // 100.64.0.0/10 CGNAT
  if (a === 127) return true; // 127.0.0.0/8 loopback
  if (a === 169 && b === 254) return true; // 169.254.0.0/16 link-local & cloud metadata
  if (a === 172 && b >= 16 && b <= 31) return true; // 172.16.0.0/12 RFC1918
  if (a === 192 && b === 168) return true; // 192.168.0.0/16 RFC1918
  if (a >= 224) return true; // multicast & reserved
  return false;
}

/**
 * Checks whether an IPv6 address (including IPv4-mapped `::ffff:a.b.c.d`)
 * belongs to loopback, link-local, unique-local, multicast, or unspecified space.
 */
export function isBlockedIp(rawIp: string): boolean {
  const ip = rawIp.trim().toLowerCase();
  const kind = net.isIP(ip);
  if (kind === 4) return isBlockedIpv4(ip);
  if (kind !== 6) return true;

  if (ip === '::' || ip === '::1') return true;
  if (ip.startsWith('fe80:') || ip.startsWith('fe90:') || ip.startsWith('fea0:') || ip.startsWith('feb0:')) {
    return true; // link-local fe80::/10
  }
  if (ip.startsWith('fc') || ip.startsWith('fd')) return true; // ULA fc00::/7
  if (ip.startsWith('ff')) return true; // multicast

  // IPv4-mapped IPv6 in dotted form (::ffff:127.0.0.1) or hex form (::ffff:7f00:1)
  if (ip.startsWith('::ffff:')) {
    const tail = ip.slice('::ffff:'.length);
    if (net.isIPv4(tail)) return isBlockedIpv4(tail);
    const hexMatch = /^([0-9a-f]{1,4}):([0-9a-f]{1,4})$/.exec(tail);
    if (hexMatch !== null) {
      const hi = Number.parseInt(hexMatch[1] ?? '0', 16);
      const lo = Number.parseInt(hexMatch[2] ?? '0', 16);
      const v4 = `${(hi >> 8) & 255}.${hi & 255}.${(lo >> 8) & 255}.${lo & 255}`;
      return isBlockedIpv4(v4);
    }
    return true;
  }

  return false;
}

/**
 * SSRF-hardened URL validator designed to be called on initial input AND
 * re-called at every redirect hop to prevent DNS rebinding attacks.
 */
export class SsrfGuardService {
  constructor(private readonly lookupFn: LookupAllFn = defaultLookup) {}

  validateSyntax(rawUrl: string): SsrfValidationResult {
    let parsed: URL;
    try {
      parsed = new URL(rawUrl.trim());
    } catch {
      return { allowed: false, reason: 'INVALID_URL' };
    }

    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
      return { allowed: false, reason: 'DISALLOWED_SCHEME' };
    }
    if (parsed.username !== '' || parsed.password !== '') {
      return { allowed: false, reason: 'EMBEDDED_CREDENTIALS' };
    }

    const hostname = parsed.hostname.toLowerCase();
    if (
      hostname === '' ||
      hostname === 'localhost' ||
      hostname.endsWith('.localhost') ||
      hostname.endsWith('.internal') ||
      hostname.endsWith('.local')
    ) {
      return { allowed: false, reason: 'BLOCKED_HOST' };
    }

    const bareHost = hostname.startsWith('[') && hostname.endsWith(']')
      ? hostname.slice(1, -1)
      : hostname;
    if (net.isIP(bareHost) !== 0 && isBlockedIp(bareHost)) {
      return { allowed: false, reason: 'BLOCKED_IP' };
    }

    return {
      allowed: true,
      normalizedUrl: parsed.toString(),
      hostname: bareHost,
    };
  }

  async validateWithDns(rawUrl: string): Promise<SsrfValidationResult> {
    const syntax = this.validateSyntax(rawUrl);
    if (!syntax.allowed || syntax.hostname === undefined) return syntax;

    const host = syntax.hostname;
    if (net.isIP(host) !== 0) {
      return isBlockedIp(host)
        ? { allowed: false, reason: 'BLOCKED_IP' }
        : { ...syntax, resolvedIps: [host] };
    }

    let ips: readonly string[];
    try {
      ips = await this.lookupFn(host);
    } catch {
      return { allowed: false, reason: 'DNS_FAILED' };
    }

    if (ips.length === 0) {
      return { allowed: false, reason: 'DNS_EMPTY' };
    }

    for (const ip of ips) {
      if (isBlockedIp(ip)) {
        return { allowed: false, reason: 'BLOCKED_IP' };
      }
    }

    return { ...syntax, resolvedIps: ips };
  }
}

export interface UrlCheckSummary {
  readonly safeToInspect: boolean;
  readonly reason?: string;
  readonly normalizedUrl?: string;
  readonly hostname?: string;
  readonly redirectCount: number;
  readonly isShortened: boolean;
}
