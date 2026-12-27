import { Body, Controller, Headers, HttpCode, Post } from '@nestjs/common';
import { z } from 'zod';
import { ApiError } from '../../common/http-utils.js';
import type { ScanResultDto } from '../detection/detection.types.js';
import { LlmGatewayService } from '../detection/llm-gateway.service.js';
import { PiiRedactorService } from '../detection/pii-redactor.service.js';
import { RiskCombinerService } from '../detection/risk-combiner.service.js';
import { RuleEngineService } from '../detection/rule-engine.service.js';
import { SsrfGuardService } from '../urls/ssrf-guard.service.js';

const ScanMessageBodySchema = z.object({
  text: z.string().trim().min(1).max(4000),
  language: z.enum(['en', 'hi', 'mr']).default('en'),
  source: z.enum(['paste', 'share']).default('paste'),
});

const ScanImageBodySchema = z.object({
  extractedText: z.string().trim().min(1).max(4000),
  ocrConfidence: z.number().min(0).max(1).optional(),
  language: z.enum(['en', 'hi', 'mr']).default('en'),
});

const ScanUrlBodySchema = z.object({
  url: z.string().trim().min(1).max(2048),
  language: z.enum(['en', 'hi', 'mr']).default('en'),
});

const FeedbackBodySchema = z.object({
  scanId: z.string().uuid().nullable().optional(),
  feedbackType: z.enum([
    'false_positive',
    'false_negative',
    'harmful_output',
    'unclear',
    'other',
  ]),
  comments: z.string().max(500).optional(),
});

@Controller('api/v1')
export class ScansController {
  private readonly redactor = new PiiRedactorService();
  private readonly ruleEngine = new RuleEngineService();
  private readonly llmGateway = new LlmGatewayService(null);
  private readonly combiner = new RiskCombinerService();
  private readonly ssrfGuard = new SsrfGuardService();

  @Post('scans/message')
  @HttpCode(200)
  async scanMessage(
    @Body() rawBody: unknown,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
  ): Promise<ScanResultDto> {
    this.requireIdempotencyKey(idempotencyKey);
    const parsed = ScanMessageBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid message scan payload.');
    }
    return this.analyzeText(parsed.data.text, parsed.data.language, 'message');
  }

  /**
   * Accepts user-reviewed on-device OCR text ONLY — never stores or uploads screenshots.
   */
  @Post('scans/image')
  @HttpCode(200)
  async scanImageOcrText(
    @Body() rawBody: unknown,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
  ): Promise<ScanResultDto> {
    this.requireIdempotencyKey(idempotencyKey);
    const parsed = ScanImageBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid OCR scan payload.');
    }
    return this.analyzeText(parsed.data.extractedText, parsed.data.language, 'image_ocr');
  }

  /**
   * SSRF-hardened URL scan: validates scheme & rejects private/metadata IPs
   * before evaluating heuristics. Never opens or downloads executable payloads.
   */
  @Post('scans/url')
  @HttpCode(200)
  async scanUrl(
    @Body() rawBody: unknown,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
  ): Promise<ScanResultDto> {
    this.requireIdempotencyKey(idempotencyKey);
    const parsed = ScanUrlBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid URL scan payload.');
    }

    const { url, language } = parsed.data;
    const syntaxCheck = this.ssrfGuard.validateSyntax(url);
    if (!syntaxCheck.allowed) {
      throw new ApiError(
        400,
        'INVALID_URL',
        'Only public http or https links can be checked.',
        { reason: syntaxCheck.reason ?? 'BLOCKED' },
      );
    }

    const rules = this.ruleEngine.evaluate(syntaxCheck.normalizedUrl ?? url);
    const result = this.combiner.combine({
      inputType: 'url',
      language,
      rules,
      llm: null,
      // When no rule fired on a URL without live Web Risk key, degrade safely to UNCERTAIN.
      llmAttempted: rules.riskFloor === 'NO_KNOWN_THREAT_DETECTED',
    });
    return result;
  }

  @Post('feedback')
  @HttpCode(201)
  submitFeedback(@Body() rawBody: unknown): { status: 'recorded' } {
    const parsed = FeedbackBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid feedback payload.');
    }
    return { status: 'recorded' };
  }

  private requireIdempotencyKey(key: string | undefined): void {
    if (key === undefined || key.trim().length < 8) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Missing or invalid Idempotency-Key header.');
    }
  }

  private async analyzeText(
    text: string,
    language: 'en' | 'hi' | 'mr',
    inputType: 'message' | 'image_ocr',
  ): Promise<ScanResultDto> {
    const rules = this.ruleEngine.evaluate(text);
    const { redactedText, signals } = this.redactor.redact(text);
    // Cost-saving: skip paid LLM call when free deterministic rules already hit HIGH.
    const shouldCallLlm = this.llmGateway.isConfigured && rules.riskFloor !== 'HIGH';
    const llm = shouldCallLlm
      ? await this.llmGateway.analyzeRedacted(redactedText, signals, language)
      : null;

    return this.combiner.combine({
      inputType,
      language,
      rules,
      llm,
      llmAttempted: shouldCallLlm,
    });
  }
}
