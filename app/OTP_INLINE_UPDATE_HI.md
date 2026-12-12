# ईमेल OTP Inline Update

- वेबसाइट registration में browser prompt हटाकर उसी registration form के नीचे OTP input लगाया गया है।
- OTP भेजने के बाद 60 सेकंड का countdown हर सेकंड अपडेट होता है; समय पूरा होने पर Resend OTP सक्रिय होता है।
- Pending OTP state (ईमेल, नाम, मोबाइल, resend deadline) localStorage में रखी जाती है, ताकि page refresh/बंद करके वापस आने पर OTP चरण वापस दिखे। पासवर्ड सुरक्षा के लिए localStorage में सेव नहीं किया जाता; page दोबारा खुलने पर ग्राहक उसे फिर भर सकता है।
- सफल OTP verification के बाद ही Firebase account creation जारी होता है।
- Website Firebase Web API key को उपयोगकर्ता द्वारा पुष्टि की गई वर्तमान key से sync किया गया है।

नोट: यह अपडेट वेबसाइट के `website/index.html` में है। Flutter app के registration dialogs को inline OTP form में बदलना अलग Flutter UI update है; इस ZIP में Flutter dialog अभी बदला नहीं गया है।
