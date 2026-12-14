const request = require('supertest');
const app = require('./app');

afterEach(() => {
  jest.restoreAllMocks();
});

test('GET /health reports that the frontend is running', async () => {
  await request(app).get('/health').expect(200);
});

test('GET / renders the name from the backend', async () => {
  const fetch = jest
    .spyOn(globalThis, 'fetch')
    .mockResolvedValue(Response.json({ text: 'backend microservice' }));

  const response = await request(app).get('/').expect(200);

  expect(fetch).toHaveBeenCalledWith('http://sample-app-backend-service', {
    signal: expect.any(AbortSignal),
  });
  expect(response.text).toContain('<b>backend microservice</b>');
});

test('GET / escapes HTML received from the backend', async () => {
  jest
    .spyOn(globalThis, 'fetch')
    .mockResolvedValue(Response.json({ text: '<script>alert("hi")</script>' }));

  const response = await request(app).get('/').expect(200);

  expect(response.text).toContain(
    '&lt;script&gt;alert(&#34;hi&#34;)&lt;/script&gt;',
  );
});

test.each([
  ['a connection failure', () => Promise.reject(new TypeError('fetch failed'))],
  ['an HTTP error', () => Response.json({}, { status: 503 })],
  ['invalid JSON', () => new Response('invalid JSON')],
  ['a missing message', () => Response.json({})],
])('GET / returns 502 for %s', async (_description, backendResponse) => {
  jest.spyOn(console, 'error').mockImplementation(() => {});
  jest.spyOn(globalThis, 'fetch').mockImplementation(backendResponse);

  await request(app)
    .get('/')
    .expect(
      502,
      'Could not load the message from the backend. Please try again later.',
    );
});

test('GET / returns 504 when the backend times out', async () => {
  jest.spyOn(console, 'error').mockImplementation(() => {});
  const reason = new DOMException('Timed out', 'TimeoutError');
  jest.spyOn(AbortSignal, 'timeout').mockReturnValue(AbortSignal.abort(reason));
  jest.spyOn(globalThis, 'fetch').mockRejectedValue(reason);

  await request(app)
    .get('/')
    .expect(504, 'The backend took too long to respond. Please try again.');
});
