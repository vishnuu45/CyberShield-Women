library;

String currentAppLanguage = 'English';

const Map<String, Map<String, String>> _translations = {
  'Telugu': {
    'CyberShield Women': 'సైబర్‌షీల్డ్ మహిళలు',
    'Your safety. Your protection. Your confidence.':
        'మీ భద్రత. మీ రక్షణ. మీ ఆత్మవిశ్వాసం.',
    'Login': 'లాగిన్',
    'Register': 'నమోదు',
    'Welcome back': 'తిరిగి స్వాగతం',
    'Create your account': 'మీ ఖాతాను సృష్టించండి',
    'Login to access your safety dashboard.':
        'మీ భద్రతా డ్యాష్‌బోర్డ్‌ను చూడటానికి లాగిన్ అవ్వండి.',
    'Create an account to use CyberShield Women.':
        'CyberShield Women ఉపయోగించడానికి ఖాతాను సృష్టించండి.',
    'Email address': 'ఈమెయిల్ చిరునామా',
    'Password': 'పాస్‌వర్డ్',
    'Enter your password': 'మీ పాస్‌వర్డ్ నమోదు చేయండి',
    'Forgot password?': 'పాస్‌వర్డ్ మర్చిపోయారా?',
    'LOGIN': 'లాగిన్',
    'CREATE ACCOUNT': 'ఖాతా సృష్టించండి',
    'Continue with Google': 'Google ద్వారా కొనసాగించండి',
    'Your account is protected using Firebase Authentication.':
        'మీ ఖాతా Firebase Authentication ద్వారా రక్షించబడింది.',
    'Incidents Reported': 'నివేదించిన సంఘటనలు',
    'Evidence Secured': 'భద్రపరిచిన సాక్ష్యాలు',
    'Welcome to CyberShield Women': 'CyberShield Women కు స్వాగతం',
    'Safety Services': 'భద్రతా సేవలు',
    'Emergency': 'అత్యవసరం',
    'SOS Emergency': 'అత్యవసర SOS',
    'Hold to send an emergency alert with your live location.':
        'మీ ప్రస్తుత స్థానంతో అత్యవసర హెచ్చరిక పంపడానికి నొక్కి పట్టుకోండి.',
    'SOS History': 'SOS చరిత్ర',
    'View your past SOS alerts and their status.':
        'మీ గత SOS హెచ్చరికలు మరియు వాటి స్థితిని చూడండి.',
    'Emergency Contacts': 'అత్యవసర సంప్రదింపులు',
    'Manage who receives your location during SOS.':
        'SOS సమయంలో మీ స్థానాన్ని ఎవరు పొందాలో నిర్వహించండి.',
    'Safe Routes': 'సురక్షిత మార్గాలు',
    'Get a real route to a safe destination.':
        'సురక్షిత గమ్యస్థానానికి మార్గాన్ని పొందండి.',
    'Nearby Police Stations': 'సమీప పోలీస్ స్టేషన్లు',
    'Find and contact the closest police station.':
        'సమీప పోలీస్ స్టేషన్‌ను కనుగొని సంప్రదించండి.',
    'Incident Reporting': 'సంఘటన నివేదిక',
    'Report Incident': 'సంఘటనను నివేదించండి',
    'Report a cyber or safety-related incident.':
        'సైబర్ లేదా భద్రతకు సంబంధించిన సంఘటనను నివేదించండి.',
    'My Incidents': 'నా సంఘటనలు',
    'View your submitted safety incidents.':
        'మీరు సమర్పించిన భద్రతా సంఘటనలను చూడండి.',
    'Cyber Safety Tools': 'సైబర్ భద్రతా సాధనాలు',
    'Screenshot Scam Analyzer': 'స్క్రీన్‌షాట్ మోసం విశ్లేషణ',
    'Extract text (OCR) from a screenshot and detect scam patterns.':
        'స్క్రీన్‌షాట్ నుండి వచనాన్ని తీసి మోసపు సంకేతాలను గుర్తించండి.',
    'Phishing URL Checker': 'ఫిషింగ్ URL తనిఖీ',
    'Check if a URL shows phishing risk indicators.':
        'URL లో ఫిషింగ్ ప్రమాద సూచనలు ఉన్నాయో తనిఖీ చేయండి.',
    'Scam Call Analyzer': 'మోసపూరిత కాల్ విశ్లేషణ',
    'Analyze a suspicious call for scam indicators.':
        'అనుమానాస్పద కాల్‌లో మోసపు సూచనలను విశ్లేషించండి.',
    'Evidence Vault': 'సాక్ష్యాల భద్రపరచడం',
    'Securely store AES-256 encrypted evidence.':
        'AES-256 ఎన్‌క్రిప్షన్‌తో సాక్ష్యాలను సురక్షితంగా భద్రపరచండి.',
    'Learn & Help': 'నేర్చుకోండి & సహాయం',
    'Awareness Hub': 'అవగాహన కేంద్రం',
    'Learn about cyber safety and best practices.':
        'సైబర్ భద్రత మరియు ఉత్తమ పద్ధతుల గురించి తెలుసుకోండి.',
    'About & Help': 'వివరాలు & సహాయం',
    'App version, author info, and support contacts.':
        'యాప్ వెర్షన్, రచయిత వివరాలు మరియు సహాయ సంప్రదింపులు.',
    'Settings & Profile': 'సెట్టింగ్‌లు & ప్రొఫైల్',
    'Update your profile, emergency contact, language, and theme.':
        'మీ ప్రొఫైల్, అత్యవసర సంప్రదింపు, భాష మరియు థీమ్‌ను మార్చండి.',
    'Settings': 'సెట్టింగ్‌లు',
    'Personal information': 'వ్యక్తిగత సమాచారం',
    'Full name': 'పూర్తి పేరు',
    'Phone number': 'ఫోన్ నంబర్',
    'Emergency contact name': 'అత్యవసర సంప్రదింపు పేరు',
    'Emergency contact phone': 'అత్యవసర ఫోన్ నంబర్',
    'App preferences': 'యాప్ ప్రాధాన్యతలు',
    'Language': 'భాష',
    'Appearance': 'రూపం',
    'Light': 'లైట్',
    'Dark': 'డార్క్',
    'System default': 'సిస్టమ్ డిఫాల్ట్',
    'Save Settings': 'సెట్టింగ్‌లను సేవ్ చేయండి',
    'Saving...': 'సేవ్ అవుతోంది...',
    'Settings saved successfully.': 'సెట్టింగ్‌లు విజయవంతంగా సేవ్ అయ్యాయి.',
    'Please sign in again.': 'దయచేసి మళ్లీ లాగిన్ అవ్వండి.',
    'Enter your full name': 'మీ పూర్తి పేరు నమోదు చేయండి',
    'Enter a valid phone number': 'చెల్లుబాటు అయ్యే ఫోన్ నంబర్ నమోదు చేయండి',
    'Switch to light mode': 'లైట్ మోడ్‌కు మార్చండి',
    'Switch to dark mode': 'డార్క్ మోడ్‌కు మార్చండి',
    'Logout': 'లాగ్ అవుట్',
  },
  'Tamil': {
    'CyberShield Women': 'சைபர்‌ஷீல்டு பெண்கள்',
    'Your safety. Your protection. Your confidence.':
        'உங்கள் பாதுகாப்பு. உங்கள் நம்பிக்கை.',
    'Login': 'உள்நுழை',
    'Register': 'பதிவு செய்',
    'Welcome back': 'மீண்டும் வரவேற்கிறோம்',
    'Create your account': 'உங்கள் கணக்கை உருவாக்கவும்',
    'Login to access your safety dashboard.':
        'பாதுகாப்பு டாஷ்போர்டைப் பார்க்க உள்நுழையவும்.',
    'Create an account to use CyberShield Women.':
        'CyberShield Women பயன்படுத்தக் கணக்கை உருவாக்கவும்.',
    'Email address': 'மின்னஞ்சல் முகவரி',
    'Password': 'கடவுச்சொல்',
    'Enter your password': 'கடவுச்சொல்லை உள்ளிடவும்',
    'Forgot password?': 'கடவுச்சொல் மறந்துவிட்டதா?',
    'LOGIN': 'உள்நுழை',
    'CREATE ACCOUNT': 'கணக்கை உருவாக்கு',
    'Continue with Google': 'Google மூலம் தொடரவும்',
    'Your account is protected using Firebase Authentication.':
        'உங்கள் கணக்கு Firebase Authentication மூலம் பாதுகாக்கப்படுகிறது.',
    'Incidents Reported': 'புகாரளிக்கப்பட்ட சம்பவங்கள்',
    'Evidence Secured': 'பாதுகாக்கப்பட்ட ஆதாரங்கள்',
    'Welcome to CyberShield Women': 'CyberShield Women-க்கு வரவேற்கிறோம்',
    'Safety Services': 'பாதுகாப்புச் சேவைகள்',
    'Emergency': 'அவசரம்',
    'SOS Emergency': 'அவசர SOS',
    'Hold to send an emergency alert with your live location.':
        'உங்கள் தற்போதைய இருப்பிடத்துடன் அவசர எச்சரிக்கையை அனுப்ப அழுத்திப் பிடிக்கவும்.',
    'SOS History': 'SOS வரலாறு',
    'View your past SOS alerts and their status.':
        'முந்தைய SOS எச்சரிக்கைகளையும் அவற்றின் நிலையையும் பார்க்கவும்.',
    'Emergency Contacts': 'அவசரத் தொடர்புகள்',
    'Manage who receives your location during SOS.':
        'SOS நேரத்தில் உங்கள் இருப்பிடத்தைப் பெறுபவர்களை நிர்வகிக்கவும்.',
    'Safe Routes': 'பாதுகாப்பான வழிகள்',
    'Get a real route to a safe destination.':
        'பாதுகாப்பான இடத்திற்கான வழியைப் பெறவும்.',
    'Nearby Police Stations': 'அருகிலுள்ள காவல் நிலையங்கள்',
    'Find and contact the closest police station.':
        'அருகிலுள்ள காவல் நிலையத்தைக் கண்டுபிடித்து தொடர்புகொள்ளவும்.',
    'Incident Reporting': 'சம்பவ அறிக்கை',
    'Report Incident': 'சம்பவத்தைப் புகாரளி',
    'Report a cyber or safety-related incident.':
        'சைபர் அல்லது பாதுகாப்பு சம்பவத்தைப் புகாரளிக்கவும்.',
    'My Incidents': 'எனது சம்பவங்கள்',
    'View your submitted safety incidents.':
        'நீங்கள் சமர்ப்பித்த பாதுகாப்புச் சம்பவங்களைப் பார்க்கவும்.',
    'Cyber Safety Tools': 'சைபர் பாதுகாப்புக் கருவிகள்',
    'Screenshot Scam Analyzer': 'ஸ்கிரீன்ஷாட் மோசடி ஆய்வு',
    'Extract text (OCR) from a screenshot and detect scam patterns.':
        'ஸ்கிரீன்ஷாட்டிலிருந்து உரையை எடுத்து மோசடி அறிகுறிகளைக் கண்டறியவும்.',
    'Phishing URL Checker': 'ஃபிஷிங் URL சரிபார்ப்பு',
    'Check if a URL shows phishing risk indicators.':
        'URL-ல் ஃபிஷிங் அபாய அறிகுறிகள் உள்ளனவா எனச் சரிபார்க்கவும்.',
    'Scam Call Analyzer': 'மோசடி அழைப்பு ஆய்வு',
    'Analyze a suspicious call for scam indicators.':
        'சந்தேகமான அழைப்பில் மோசடி அறிகுறிகளை ஆய்வு செய்யவும்.',
    'Evidence Vault': 'ஆதாரப் பாதுகாப்பகம்',
    'Securely store AES-256 encrypted evidence.':
        'AES-256 குறியாக்கத்துடன் ஆதாரங்களைப் பாதுகாப்பாகச் சேமிக்கவும்.',
    'Learn & Help': 'கற்றல் & உதவி',
    'Awareness Hub': 'விழிப்புணர்வு மையம்',
    'Learn about cyber safety and best practices.':
        'சைபர் பாதுகாப்பு மற்றும் சிறந்த நடைமுறைகளை அறியவும்.',
    'About & Help': 'பற்றி & உதவி',
    'App version, author info, and support contacts.':
        'செயலி பதிப்பு, ஆசிரியர் விவரங்கள் மற்றும் உதவித் தொடர்புகள்.',
    'Settings & Profile': 'அமைப்புகள் & சுயவிவரம்',
    'Update your profile, emergency contact, language, and theme.':
        'சுயவிவரம், அவசரத் தொடர்பு, மொழி மற்றும் தோற்றத்தை மாற்றவும்.',
    'Settings': 'அமைப்புகள்',
    'Personal information': 'தனிப்பட்ட தகவல்',
    'Full name': 'முழுப் பெயர்',
    'Phone number': 'தொலைபேசி எண்',
    'Emergency contact name': 'அவசரத் தொடர்புப் பெயர்',
    'Emergency contact phone': 'அவசரத் தொடர்பு எண்',
    'App preferences': 'செயலி விருப்பங்கள்',
    'Language': 'மொழி',
    'Appearance': 'தோற்றம்',
    'Light': 'ஒளி',
    'Dark': 'இருள்',
    'System default': 'கணினி இயல்புநிலை',
    'Save Settings': 'அமைப்புகளைச் சேமி',
    'Saving...': 'சேமிக்கிறது...',
    'Settings saved successfully.': 'அமைப்புகள் வெற்றிகரமாகச் சேமிக்கப்பட்டன.',
    'Please sign in again.': 'மீண்டும் உள்நுழையவும்.',
    'Enter your full name': 'முழுப் பெயரை உள்ளிடவும்',
    'Enter a valid phone number': 'சரியான தொலைபேசி எண்ணை உள்ளிடவும்',
    'Switch to light mode': 'ஒளி பயன்முறைக்கு மாற்று',
    'Switch to dark mode': 'இருள் பயன்முறைக்கு மாற்று',
    'Logout': 'வெளியேறு',
  },
};

String tr(String text) {
  return _translations[currentAppLanguage]?[text] ?? text;
}

void setCurrentAppLanguage(String language) {
  currentAppLanguage = language;
}
