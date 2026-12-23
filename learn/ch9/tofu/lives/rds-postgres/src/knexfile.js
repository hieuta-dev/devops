const fs = require('fs').promises;

module.exports = {
  client: 'postgresql',

  connection: async () => {
    const rdsCaCert = await fs.readFile(
      'rds-ap-southeast-2-ca-cert.pem',
      'utf8'
    );

    return {
      host: process.env.DB_HOST,
      port: Number(process.env.DB_PORT),
      database: process.env.DB_NAME,
      user: process.env.DB_USERNAME,
      password: process.env.DB_PASSWORD,

      ssl: {
        ca: rdsCaCert,
        rejectUnauthorized: true,
        servername: process.env.DB_HOST
      }
    };
  },

  debug: true
};