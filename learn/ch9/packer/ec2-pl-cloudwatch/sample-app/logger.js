const winston = require('winston');

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',

  defaultMeta: {
    service: 'bank-api',
    environment: process.env.NODE_ENV || 'development'
  },

  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),

  transports: [
    new winston.transports.Console(),

    new winston.transports.File({
      filename: '/var/log/bank/app.log',
      maxsize: 10 * 1024 * 1024,
      maxFiles: 5
    })
  ]
});

module.exports = logger;