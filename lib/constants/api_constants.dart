// API constants and placeholder keys.
// Replace the values of WEATHER_API_KEY and NLP_API_KEY with your real keys.

const String WEATHER_API_KEY = 'd4d35841aab248109eb193510250112';
const String NLP_API_KEY = 'd27f8d7194003e90a263145e21fb61f1c2c910b5';

const String WEATHER_BASE_URL = 'http://api.weatherapi.com/v1';
const String NLP_SUMMARIZE_URL = 'https://api.nlpcloud.io/v1/bart-large-cnn/summarization';

// Notes:
// - Fill in the API keys before running the app.
// - WEATHER_BASE_URL will be used to call /current.json with key and q params.