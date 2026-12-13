const fs = require('fs').promises;

module.exports = {
  
  client: 'postgresql',

  connection: async () => {
    
    const rdsCaCert = await fs.readFile('rds-us-east-2-ca-cert.pem');

    
    return {
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  database: process.env.DB_NAME,
  user: process.env.DB_USERNAME,
  password: process.env.DB_PASSWORD,

  ssl: {
    rejectUnauthorized: true,
    servername: process.env.PROXY_ENDPOINT
  }
    }
  },


  debug: true
};