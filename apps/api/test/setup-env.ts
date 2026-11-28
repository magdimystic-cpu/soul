// Loaded before every e2e suite (and before AppModule validates the environment).
process.env.LOG_LEVEL = 'silent';
// Small limit so the rate-limit test runs fast (overrides THROTTLE_LIMIT from .env).
process.env.THROTTLE_LIMIT = '20';
