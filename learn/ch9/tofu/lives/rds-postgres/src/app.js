const knex = require('knex');
const knexConfig = require('./knexfile.js');
const knexClient = knex(knexConfig);

const timeout = Number(process.env.DB_QUERY_TIMEOUT || 15) * 1000;

exports.handler = async (event, context) => {
  const result = await knexClient('customers')
    .select()
    .where('date_of_birth', '>', '1950-12-31')
    .timeout(timeout, { cancel: true });

  return {
    statusCode: 200,
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ result })
  };
};