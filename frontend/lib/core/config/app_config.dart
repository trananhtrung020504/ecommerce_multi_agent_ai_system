

class AppConfig {
  static const String NGROK_PUBLIC_URL = 'https://51cf-2001-ee0-4f4e-f560-b016-6deb-fd56-cb85.ngrok-free.app';  
  static const String NGROK_PYTHON_URL = 'http://192.168.1.5:8000';  

  static String get socketIOUrl => NGROK_PUBLIC_URL;


  static String get nodeApiUrl => NGROK_PUBLIC_URL;


  static String get mobileApiUrl => '$NGROK_PUBLIC_URL/api/mobile';


  static String get pythonBackendUrl => NGROK_PYTHON_URL;



  static const int socketReconnectAttempts = 10;

  static const int socketReconnectDelay = 1000;

  static const int socketReconnectDelayMax = 5000;

  static const int connectionTimeout = 10;

  static const int receiveTimeout = 10;


}
