class ApiConstants {
  static const String baseUrl = 'http://localhost:5000/api';
  static const String socketUrl = 'http://localhost:5000';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  // Locations
  static const String locations = '/locations';
  
  // Crowd
  static const String crowdStats = '/crowd/stats';
  static const String crowdHistory = '/crowd/history'; // + /:loc_id

  // Predictions
  static const String predictions = '/predictions'; // + /:loc_id

  // Alerts
  static const String alerts = '/alerts';

  // Emergency
  static const String sos = '/emergency/sos';
  static const String activeEmergency = '/emergency/active';

  // Incidents
  static const String incidents = '/incidents';

  // Tasks
  static const String tasks = '/tasks';

  // Medical
  static const String medicalAlerts = '/medical/alerts';
  static const String medicalAlert = '/medical/alert';
}
