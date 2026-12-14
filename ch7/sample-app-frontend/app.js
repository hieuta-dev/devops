const express = require('express');

const app = express();
const backendHost = 'http://sample-app-backend-service';

app.set('view engine', 'ejs');

app.get('/health', (req, res) => {
  res.sendStatus(200);
});

app.get('/', async (req, res) => {
  const signal = AbortSignal.timeout(100000);
  let name;

  try {
    const response = await fetch(backendHost, { signal });
    if (!response.ok) {
      throw new Error(`Backend returned HTTP ${response.status}`);
    }

    const responseBody = await response.json();
    if (typeof responseBody?.text !== 'string') {
      throw new Error('Backend response is missing the text field');
    }
    name = responseBody.text;
  } catch (error) {
    console.error('Could not load the backend message:', error);
    if (signal.aborted) {
      return res
        .status(504)
        .type('text')
        .send('The backend took too long to respond. Please try again.');
    }
    return res.status(502).json({
      message: error.message,
      code: error.code,
      backendStatus: error.response?.status,
      backendHeaders: error.response?.headers,
      backendData: error.response?.data,
      stack: error.stack
    });
  }

  res.render('hello', { name });
});

module.exports = app;
