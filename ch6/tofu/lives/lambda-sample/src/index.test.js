const assert = require("node:assert/strict");
const { test } = require("node:test");
const { promisify } = require("node:util");
const { handler } = require("./index.js");

const invoke = promisify(handler);

test("returns the name for an HTTP API event on /name", async () => {
  const response = await invoke({ rawPath: "/name" }, {});

  assert.deepEqual(response, { statusCode: 200, body: "Hieu" });
});

test("uses path for a REST API event without rawPath", async () => {
  const response = await invoke({ path: "/name" }, {});

  assert.deepEqual(response, { statusCode: 200, body: "Hieu" });
});

test("uses rawPath when both path fields are present", async () => {
  const response = await invoke({ rawPath: "/", path: "/name" }, {});

  assert.deepEqual(response, { statusCode: 200, body: "Hello, World!" });
});

test("returns the greeting for an unmapped path", async () => {
  const response = await invoke({ rawPath: "/other" }, {});

  assert.deepEqual(response, { statusCode: 200, body: "Hello, World!" });
});
