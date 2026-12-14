const express = require('express');

const app = express();
app.set('view engine', 'ejs');

function createRouter(version) {
  const router = express.Router();

  router.get('/', (req, res) => {
    res.json({ text: `backend microservice ${version}`, version });
  });

  router.get('/name/:name', (req, res) => {
    res.render('hello', { name: req.params.name, version });
  });

  return router;
}

app.use('/v1', createRouter('v1'));
app.use('/v2', createRouter('v2'));

// Giữ route cũ để không vỡ health check / client đang gọi "/"
app.get('/', (req, res) => {
  res.json({ text: 'backend microservice' });
});

module.exports = app;