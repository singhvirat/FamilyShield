import type { Language, RiskLevel, ScamCategory } from './detection.types.js';

export const DISCLAIMER_COPY: Readonly<Record<Language, string>> = {
  en: 'Automated check can make mistakes and is not a guarantee. Always confirm with your bank.',
  hi: 'यह जाँच गलत भी हो सकती है, यह गारंटी नहीं है। हमेशा अपने बैंक से पुष्टि करें।',
  mr: 'ही तपासणी चुकू शकते आणि हमी नाही. नेहमी आपल्या बँकेशी खात्री करा.',
};

export const VERDICT_HEADLINES: Readonly<Record<RiskLevel, Readonly<Record<Language, string>>>> = {
  HIGH: {
    en: 'High risk: do not pay or click',
    hi: 'उच्च जोखिम: पैसे न भेजें, लिंक न खोलें',
    mr: 'उच्च धोका: पैसे पाठवू नका, लिंक उघडू नका',
  },
  SUSPICIOUS: {
    en: 'Suspicious: check carefully before acting',
    hi: 'संदिग्ध: पहले ध्यान से जाँचें',
    mr: 'संशयास्पद: कोणतीही कृती करण्यापूर्वी तपासा',
  },
  UNCERTAIN: {
    en: 'Could not verify: stay careful',
    hi: 'पक्की जाँच नहीं हो सकी: सावधान रहें',
    mr: 'खात्री करता आली नाही: काळजी घ्या',
  },
  NO_KNOWN_THREAT_DETECTED: {
    en: 'No known threat found',
    hi: 'कोई जाना-पहचाना खतरा नहीं मिला',
    mr: 'कोणताही ओळखीचा धोका आढळला नाही',
  },
};

export const RECOMMENDED_ACTIONS: Readonly<Record<RiskLevel, Readonly<Record<Language, readonly string[]>>>> = {
  HIGH: {
    en: [
      'Do not open any link or share any OTP or UPI PIN.',
      'Do not send money or install any remote-access app.',
      'Verify directly with your bank using the number on your card.',
    ],
    hi: [
      'कोई भी लिंक न खोलें और OTP या UPI PIN न बताएँ।',
      'पैसे न भेजें और कोई रिमोट-एक्सेस ऐप डाउनलोड न करें।',
      'कार्ड या पासबुक पर दिए नंबर से अपने बैंक से पुष्टि करें।',
    ],
    mr: [
      'कोणतीही लिंक उघडू नका आणि OTP किंवा UPI PIN सांगू नका.',
      'पैसे पाठवू नका आणि कोणतेही रिमोट अ‍ॅप इन्स्टॉल करू नका.',
      'कार्ड किंवा पासबुकवरील नंबरवरून बँकेशी खात्री करा.',
    ],
  },
  SUSPICIOUS: {
    en: [
      'Pause and do not pay any fee or deposit right away.',
      'Talk to a trusted family member before replying.',
      'Block the sender if they pressure you for money or OTP.',
    ],
    hi: [
      'रुकें और अभी कोई फ़ीस या जमा राशि न भेजें।',
      'जवाब देने से पहले परिवार के किसी भरोसेमंद सदस्य से पूछें।',
      'पैसे या OTP के लिए दबाव डालें तो नंबर ब्लॉक करें।',
    ],
    mr: [
      'थांबा आणि आत्ता कोणतेही शुल्क किंवा पैसे पाठवू नका.',
      'उत्तर देण्यापूर्वी कुटुंबातील विश्वासू सदस्याशी बोला.',
      'पैसे किंवा OTP साठी दबाव आणल्यास नंबर ब्लॉक करा.',
    ],
  },
  UNCERTAIN: {
    en: [
      'Do not open shortened or unfamiliar links from strangers.',
      'Confirm directly with the sender on a normal phone call.',
      'Never enter bank details or OTP on an unverified page.',
    ],
    hi: [
      'अनजान व्यक्ति का छोटा या अपरिचित लिंक न खोलें।',
      'भेजने वाले से साधारण फ़ोन कॉल पर पुष्टि कर लें।',
      'अपुष्ट वेबसाइट पर बैंक जानकारी या OTP न डालें।',
    ],
    mr: [
      'अनोळखी व्यक्तीची लहान किंवा अपरिचित लिंक उघडू नका.',
      'पाठवणाऱ्याशी थेट फोन करून खात्री करा.',
      'अपुष्ट वेबसाइटवर बँक माहिती किंवा OTP देऊ नका.',
    ],
  },
  NO_KNOWN_THREAT_DETECTED: {
    en: [
      'Still never share your OTP, UPI PIN, or passwords.',
      'Confirm any money request over a direct phone call.',
      'Check again anytime something feels unusual.',
    ],
    hi: [
      'फिर भी अपना OTP, UPI PIN या पासवर्ड किसी को न दें।',
      'पैसे की किसी भी माँग की पुष्टि फ़ोन कॉल से करें।',
      'कुछ भी अजीब लगे तो दोबारा जाँच करें।',
    ],
    mr: [
      'तरीही OTP, UPI PIN किंवा पासवर्ड कोणालाही देऊ नका.',
      'पैशांची कोणतीही मागणी फोनवरून खात्री करून घ्या.',
      'काहीही संशयास्पद वाटल्यास पुन्हा तपासा.',
    ],
  },
};

export const REASON_COPY: Readonly<Record<string, Readonly<Record<Language, string>>>> = {
  OTP_PIN_REQUEST: {
    en: 'Asks you to share an OTP, PIN, or CVV',
    hi: 'OTP, PIN या CVV साझा करने को कहता है',
    mr: 'OTP, PIN किंवा CVV सांगायला सांगतो',
  },
  REMOTE_ACCESS_APP: {
    en: 'Mentions a remote-access app or APK download',
    hi: 'रिमोट-एक्सेस ऐप या APK डाउनलोड करने को कहता है',
    mr: 'रिमोट अ‍ॅप किंवा APK डाउनलोड करण्याचा उल्लेख आहे',
  },
  DIGITAL_ARREST: {
    en: 'Impersonates police, court, or government authority',
    hi: 'पुलिस, कोर्ट या सरकारी अधिकारी बनकर डराता है',
    mr: 'पोलिस, कोर्ट किंवा सरकारी अधिकारी म्हणून भीती दाखवतो',
  },
  ACCOUNT_THREAT_URGENCY: {
    en: 'Threatens to block or suspend your bank account urgently',
    hi: 'बैंक खाता तुरंत बंद होने की धमकी देता है',
    mr: 'बँक खाते तात्काळ बंद करण्याची धमकी देतो',
  },
  KYC_DEMAND: {
    en: 'Demands urgent KYC or PAN verification',
    hi: 'तुरंत KYC या PAN अपडेट करने को कहता है',
    mr: 'त्वरित KYC किंवा PAN अपडेट करायला सांगतो',
  },
  UPI_COLLECT_TRICK: {
    en: 'Asks to enter UPI PIN or scan QR to receive money',
    hi: 'पैसे पाने के लिए UPI PIN डालने या QR स्कैन करने को कहता है',
    mr: 'पैसे मिळण्यासाठी UPI PIN किंवा QR स्कॅन करायला सांगतो',
  },
  UTILITY_DISCONNECT: {
    en: 'Threatens sudden electricity disconnection over unpaid bill',
    hi: 'बिल के नाम पर तुरंत बिजली काटने की धमकी देता है',
    mr: 'बिलाच्या नावाखाली लगेच वीज कापण्याची धमकी देतो',
  },
  COURIER_SEIZURE: {
    en: 'Claims a parcel is seized by customs or contains illegal items',
    hi: 'पार्सल कस्टम में फँसने या अवैध सामान का डर दिखाता है',
    mr: 'पार्सल कस्टममध्ये अडकल्याची भीती दाखवतो',
  },
  JOB_TASK_BAIT: {
    en: 'Promises unusually easy or guaranteed daily earnings',
    hi: 'आसानी से ज़्यादा रोज़ाना कमाई का लालच देता है',
    mr: 'अवास्तव सहज रोजच्या कमाईचे आमिष दाखवतो',
  },
  TELEGRAM_TASK_GROUP: {
    en: 'Tries to move the conversation to a Telegram group',
    hi: 'बातचीत को अनजान Telegram ग्रुप में ले जाने की कोशिश करता है',
    mr: 'संभाषण अनोळखी Telegram ग्रुपवर नेण्याचा प्रयत्न करतो',
  },
  LOTTERY_PRIZE: {
    en: 'Claims an unexpected lottery, KBC, or prize win',
    hi: 'अचानक लॉटरी, KBC या इनाम जीतने का दावा करता है',
    mr: 'अचानक लॉटरी, KBC किंवा बक्षीस जिंकल्याचा दावा करतो',
  },
  FAKE_CUSTOMER_CARE: {
    en: 'Lists a personal mobile number as customer care',
    hi: 'कस्टमर केयर के नाम पर निजी मोबाइल नंबर देता है',
    mr: 'कस्टमर केअर म्हणून वैयक्तिक मोबाईल नंबर देतो',
  },
  URGENCY_PRESSURE: {
    en: 'Uses urgency to rush you into acting without thinking',
    hi: 'बिना सोचे तुरंत कदम उठाने का दबाव बनाता है',
    mr: 'विचार न करता लगेच कृती करण्यासाठी दबाव आणतो',
  },
  SHORTENED_URL: {
    en: 'Contains a shortened link that hides the real website',
    hi: 'इसमें छोटा लिंक है जो असली वेबसाइट को छुपाता है',
    mr: 'यात लहान लिंक आहे जी खरी वेबसाइट लपवते',
  },
  SUSPICIOUS_URL: {
    en: 'Contains a suspicious or lookalike website link',
    hi: 'इसमें संदिग्ध या नकली जैसा वेबसाइट लिंक है',
    mr: 'यात संशयास्पद किंवा बनावट वाटणारी वेब लिंक आहे',
  },
};

export function defaultSummaryFor(
  risk: RiskLevel,
  category: ScamCategory,
  language: Language,
): string {
  if (risk === 'HIGH') {
    return {
      en: `This message has strong warning signs of a ${category.replaceAll('_', ' ').toLowerCase()} attempt.`,
      hi: 'इस संदेश में धोखाधड़ी के गंभीर संकेत मिले हैं। कोई भुगतान न करें और लिंक न खोलें।',
      mr: 'या संदेशात फसवणुकीची गंभीर चिन्हे आढळली आहेत. पैसे पाठवू नका आणि लिंक उघडू नका.',
    }[language];
  }
  if (risk === 'SUSPICIOUS') {
    return {
      en: 'This message has warning signs commonly used in online scams. Verify before acting.',
      hi: 'इस संदेश में ऑनलाइन ठगी जैसे संकेत हैं। कदम उठाने से पहले जाँच लें।',
      mr: 'या संदेशात ऑनलाइन फसवणुकीची लक्षणे आहेत. कृती करण्यापूर्वी खात्री करा.',
    }[language];
  }
  if (risk === 'UNCERTAIN') {
    return {
      en: 'There was not enough safe information to fully verify this message. Treat it carefully.',
      hi: 'इस संदेश की पूरी पुष्टि नहीं हो सकी। कृपया सावधानी से व्यवहार करें।',
      mr: 'या संदेशाची पूर्ण खात्री करता आली नाही. कृपया काळजीपूर्वक पाऊल उचला.',
    }[language];
  }
  return {
    en: 'No common scam signs were spotted. This is NOT a guarantee that the message is safe.',
    hi: 'इसमें आम ठगी के संकेत नहीं मिले। पर यह पूरी तरह सुरक्षित होने की गारंटी नहीं है।',
    mr: 'यात नेहमीच्या फसवणुकीची चिन्हे आढळली नाहीत. तरीही ही पूर्ण सुरक्षिततेची हमी नाही.',
  }[language];
}
