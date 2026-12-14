const logger = require('./logger');

logger.info('Application started');

logger.info('Querying customers', {
  operation: 'getCustomers'
});

logger.error('Database connection timeout', {
  database: 'postgres',
  timeout_ms: 15000
});