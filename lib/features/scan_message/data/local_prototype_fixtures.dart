import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';

/// Deterministic local fixture repository used ONLY for Phase 1.5
/// senior usability testing before the Phase 2 NestJS backend is connected.
final class LocalPrototypeFixtures {
  const new();

  static const String sampleKycText =
      'Dear customer, your SBI account will be blocked today. '
      'Update KYC immediately at sbi-kyc-update.xyz to avoid suspension.';

  static const String sampleJobText =
      'Part-time work from home! Earn ₹5,000 daily just by liking videos. '
      'Join our Telegram task group now.';

  static const String sampleFamilyText =
      'Asha, I am reaching home by 7:30 PM. '
      'Should I bring milk and bananas from the market?';

  ScanResult evaluateLocal({
    required String text,
    required AppLanguage language,
  }) {
    final lower = text.toLowerCase();
    if (lower.contains('kyc') ||
        lower.contains('blocked') ||
        lower.contains('otp') ||
        lower.contains('xyz')) {
      return byKey('kyc', language, overrideText: text);
    }
    if (lower.contains('telegram') ||
        lower.contains('daily') ||
        lower.contains('earn') ||
        lower.contains('job')) {
      return byKey('job', language, overrideText: text);
    }
    if (lower.contains('bit.ly') || lower.contains('tinyurl')) {
      return byKey('short_url', language, overrideText: text);
    }
    return byKey('family', language, overrideText: text);
  }

  ScanResult byKey(String key, AppLanguage language, {String? overrideText}) {
    return switch (key) {
      'kyc' => _kycResult(language, overrideText),
      'job' => _jobResult(language, overrideText),
      'short_url' => _uncertainResult(language, overrideText),
      _ => _familyResult(language, overrideText),
    };
  }

  List<ScanSummaryItem> historyItems() => const [
    ScanSummaryItem(
      id: 'h1',
      title: 'KYC Phishing',
      inputTypeLabel: 'Message',
      dateLabel: 'Today · 10:15 AM',
      riskLevel: RiskLevel.high,
      fixtureKey: 'kyc',
    ),
    ScanSummaryItem(
      id: 'h2',
      title: 'Task / Job Scam',
      inputTypeLabel: 'Screenshot',
      dateLabel: 'Yesterday',
      riskLevel: RiskLevel.suspicious,
      fixtureKey: 'job',
    ),
    ScanSummaryItem(
      id: 'h3',
      title: 'Family Message',
      inputTypeLabel: 'Message',
      dateLabel: '22 Dec',
      riskLevel: RiskLevel.noKnownThreatDetected,
      fixtureKey: 'family',
    ),
  ];

  HighlightSpan? _spanFor(
    String text,
    String needle,
    String reasonId,
    ReasonSeverity severity,
    int badgeNumber,
  ) {
    final idx = text.toLowerCase().indexOf(needle.toLowerCase());
    if (idx < 0) return null;
    return HighlightSpan(
      start: idx,
      end: idx + needle.length,
      reasonId: reasonId,
      severity: severity,
      badgeNumber: badgeNumber,
    );
  }

  ScanResult _kycResult(AppLanguage lang, String? overrideText) {
    final msg = (overrideText == null || overrideText.trim().isEmpty)
        ? sampleKycText
        : overrideText;
    final spans = <HighlightSpan>[
      ?_spanFor(msg, 'blocked today', 'r1', ReasonSeverity.high, 1),
      ?_spanFor(msg, 'sbi-kyc-update.xyz', 'r2', ReasonSeverity.high, 2),
    ];
    final (headline, summary, steps, r1, r2) = switch (lang) {
      AppLanguage.hi => (
        'उच्च जोखिम: पैसे न भेजें, लिंक न खोलें',
        'यह नकली बैंक KYC ठगी जैसा लगता है जो आपको डराकर लिंक पर क्लिक कराना चाहता है।',
        const [
          'लिंक न खोलें और कोई OTP न बताएँ।',
          'पैसे न भेजें और कोई ऐप डाउनलोड न करें।',
          'कार्ड पर दिए नंबर से अपने बैंक को कॉल करें।',
        ],
        'खाता आज बंद होने की धमकी',
        'KYC के लिए नकली जैसा लिंक',
      ),
      AppLanguage.mr => (
        'उच्च धोका: पैसे पाठवू नका, लिंक उघडू नका',
        'हा खोट्या बँक KYC फसवणुकीसारखा संदेश आहे जो तुम्हाला घाईने लिंक उघडायला लावतो.',
        const [
          'लिंक उघडू नका आणि कोणताही OTP सांगू नका।',
          'पैसे पाठवू नका आणि कोणतेही अ‍ॅप घेऊ नका।',
          'कार्डवरील नंबरवरून बँकेशी बोला।',
        ],
        'खाते आज बंद होण्याची धमकी',
        'KYC साठी बनावट वाटणारी लिंक',
      ),
      AppLanguage.en => (
        'High risk: do not pay or click',
        'Signs of a fake bank KYC scam trying to rush you into opening an unverified link.',
        const [
          'Do not open the link or share any OTP.',
          'Do not send money or install any app.',
          'Call your bank using the number on your card.',
        ],
        'Threatens to block your bank account urgently',
        'Lookalike website link asking for KYC',
      ),
    };
    return ScanResult(
      id: 'demo-kyc',
      riskLevel: RiskLevel.high,
      scamCategory: 'KYC_PHISHING',
      headline: headline,
      summary: summary,
      recommendedActions: steps,
      reasons: [
        ScanReason(
          id: 'r1',
          label: r1,
          severity: ReasonSeverity.high,
          badgeNumber: 1,
        ),
        ScanReason(
          id: 'r2',
          label: r2,
          severity: ReasonSeverity.high,
          badgeNumber: 2,
        ),
      ],
      highlightSpans: spans,
      originalMessageInMemory: msg,
      spokenSummary: '$headline. $summary. ${steps.join('. ')}',
      createdAtLabel: 'Today',
      isLocalDemo: true,
    );
  }

  ScanResult _jobResult(AppLanguage lang, String? overrideText) {
    final msg = (overrideText == null || overrideText.trim().isEmpty)
        ? sampleJobText
        : overrideText;
    final spans = <HighlightSpan>[
      ?_spanFor(msg, 'Earn ₹5,000 daily', 'r1', ReasonSeverity.medium, 1),
      ?_spanFor(msg, 'Telegram task group', 'r2', ReasonSeverity.medium, 2),
    ];
    final (headline, summary, steps, r1, r2) = switch (lang) {
      AppLanguage.hi => (
        'संदिग्ध: पहले ध्यान से जाँचें',
        'Telegram पर रोज़ आसान कमाई का वादा अक्सर टास्क-स्कैम में होता है।',
        const [
          'कोई रजिस्ट्रेशन या जमा पैसे न दें।',
          'जवाब देने से पहले परिवार में किसी से पूछें।',
          'पैसे माँगे तो नंबर ब्लॉक करें।',
        ],
        'आसान और ज़्यादा रोज़ाना कमाई का लालच',
        'अनजान Telegram ग्रुप में बुलाना',
      ),
      AppLanguage.mr => (
        'संशयास्पद: कोणतीही कृतीपूर्वी तपासा',
        'Telegram वर सहज रोजच्या कमाईचे आमिष बहुतेक वेळा फसवणूक असते.',
        const [
          'कोणतेही नोंदणी किंवा डिपॉझिट शुल्क देऊ नका.',
          'उत्तर देण्यापूर्वी कुटुंबातील सदस्याशी बोला.',
          'पैसे मागितल्यास नंबर ब्लॉक करा.',
        ],
        'अवास्तव सहज कमाईचे आमिष',
        'अनोळखी Telegram ग्रुपवर नेण्याचा प्रयत्न',
      ),
      AppLanguage.en => (
        'Suspicious: check before acting',
        'Easy daily income via Telegram is a common task-scam pattern in India.',
        const [
          'Do not pay any joining or deposit fee.',
          'Ask a trusted family member before replying.',
          'Block the number if they ask for money.',
        ],
        'Promises unrealistic easy daily money',
        'Moves chat to an unverified Telegram group',
      ),
    };
    return ScanResult(
      id: 'demo-job',
      riskLevel: RiskLevel.suspicious,
      scamCategory: 'INVESTMENT_JOB_SCAM',
      headline: headline,
      summary: summary,
      recommendedActions: steps,
      reasons: [
        ScanReason(
          id: 'r1',
          label: r1,
          severity: ReasonSeverity.medium,
          badgeNumber: 1,
        ),
        ScanReason(
          id: 'r2',
          label: r2,
          severity: ReasonSeverity.medium,
          badgeNumber: 2,
        ),
      ],
      highlightSpans: spans,
      originalMessageInMemory: msg,
      spokenSummary: '$headline. $summary. ${steps.join('. ')}',
      createdAtLabel: 'Yesterday',
      isLocalDemo: true,
    );
  }

  ScanResult _uncertainResult(AppLanguage lang, String? overrideText) {
    final msg = (overrideText == null || overrideText.trim().isEmpty)
        ? 'Your parcel delivery needs confirmation: bit.ly/3x9Demo'
        : overrideText;
    final spans = <HighlightSpan>[
      ?_spanFor(msg, 'bit.ly/3x9Demo', 'r1', ReasonSeverity.medium, 1),
    ];
    final (headline, summary, steps, r1) = switch (lang) {
      AppLanguage.hi => (
        'पक्की जाँच नहीं हो सकी: सावधान रहें',
        'छोटा लिंक असली वेबसाइट का पता छुपाता है, इसलिए पूरी पुष्टि नहीं हो सकी।',
        const [
          'अनजान व्यक्ति का छोटा लिंक न खोलें।',
          'भेजने वाले से फ़ोन करके पूछ लें।',
          'अनजान वेबसाइट पर OTP या बैंक जानकारी न डालें।',
        ],
        'छोटा लिंक असली वेबसाइट छुपाता है',
      ),
      AppLanguage.mr => (
        'खात्री करता आली नाही: काळजी घ्या',
        'लहान केलेली लिंक खरी वेबसाइट लपवते, त्यामुळे पूर्ण खात्री झाली नाही.',
        const [
          'अनोळखी व्यक्तीची लहान लिंक उघडू नका.',
          'पाठवणाऱ्याशी थेट फोनवरून खात्री करा.',
          'अनोळखी वेबसाइटवर OTP किंवा बँक माहिती देऊ नका.',
        ],
        'लहान लिंक खरी वेबसाइट लपवते',
      ),
      AppLanguage.en => (
        'Could not verify: stay careful',
        'Shortened links hide the real destination website, so we cannot verify it fully.',
        const [
          'Do not open shortened links from strangers.',
          'Confirm with the sender on a direct call.',
          'Never enter OTP or bank details on unknown sites.',
        ],
        'Shortened link hides real web address',
      ),
    };
    return ScanResult(
      id: 'demo-url',
      riskLevel: RiskLevel.uncertain,
      scamCategory: 'MALICIOUS_URL',
      headline: headline,
      summary: summary,
      recommendedActions: steps,
      reasons: [
        ScanReason(
          id: 'r1',
          label: r1,
          severity: ReasonSeverity.medium,
          badgeNumber: 1,
        ),
      ],
      highlightSpans: spans,
      originalMessageInMemory: msg,
      spokenSummary: '$headline. $summary. ${steps.join('. ')}',
      createdAtLabel: 'Today',
      isLocalDemo: true,
    );
  }

  ScanResult _familyResult(AppLanguage lang, String? overrideText) {
    final msg = (overrideText == null || overrideText.trim().isEmpty)
        ? sampleFamilyText
        : overrideText;
    final (headline, summary, steps, r1) = switch (lang) {
      AppLanguage.hi => (
        'कोई जाना-पहचाना खतरा नहीं मिला',
        'आम ठगी के संकेत नहीं मिले। पर यह पूरी तरह सुरक्षित होने की गारंटी नहीं है।',
        const [
          'फिर भी OTP, UPI PIN या पासवर्ड न बताएँ।',
          'पैसे की माँग हो तो फ़ोन करके पक्का करें।',
          'कुछ अजीब लगे तो दोबारा जाँचें।',
        ],
        'कोई भुगतान लिंक, OTP माँग या धमकी नहीं मिली।',
      ),
      AppLanguage.mr => (
        'ओळखीचा धोका आढळला नाही',
        'नेहमीच्या फसवणुकीची चिन्हे नाहीत. तरीही ही पूर्ण सुरक्षिततेची हमी नाही.',
        const [
          'तरीही OTP, UPI PIN किंवा पासवर्ड देऊ नका.',
          'कोणी पैसे मागितल्यास फोन करून खात्री करा.',
          'काहीही संशयास्पद वाटल्यास पुन्हा तपासा.',
        ],
        'कोणतीही पेमेंट लिंक, OTP मागणी किंवा धमकी नाही.',
      ),
      AppLanguage.en => (
        'No known threat found',
        'No common scam signs spotted. This is NOT a guarantee that the message is safe.',
        const [
          'Still never share OTP, UPI PIN, or passwords.',
          'Confirm any money request over a phone call.',
          'Check again anytime something feels unusual.',
        ],
        'No suspicious link, OTP request, or urgent threat found.',
      ),
    };
    return ScanResult(
      id: 'demo-family',
      riskLevel: RiskLevel.noKnownThreatDetected,
      scamCategory: 'NONE',
      headline: headline,
      summary: summary,
      recommendedActions: steps,
      reasons: [ScanReason(id: 'r1', label: r1, severity: ReasonSeverity.info)],
      highlightSpans: const [],
      originalMessageInMemory: msg,
      spokenSummary: '$headline. $summary. ${steps.join('. ')}',
      createdAtLabel: '22 Dec',
      isLocalDemo: true,
    );
  }
}
