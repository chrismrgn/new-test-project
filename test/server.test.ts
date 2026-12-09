import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { createApp } from "../src/server.ts";

const server = createApp();
let base = "";

before(async () => {
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

after(() => server.close());

test("serves the home page", async () => {
  const res = await fetch(`${base}/`);
  assert.equal(res.status, 200);
  assert.match(await res.text(), /<h1>new-test-project<\/h1>/);
});

test("serves static assets with the right type", async () => {
  const res = await fetch(`${base}/style.css`);
  assert.equal(res.status, 200);
  assert.match(res.headers.get("content-type") ?? "", /text\/css/);
});

test("returns the server time", async () => {
  const body = (await (await fetch(`${base}/api/time`)).json()) as { now: string };
  assert.ok(!Number.isNaN(Date.parse(body.now)));
});

test("reports health", async () => {
  assert.deepEqual(await (await fetch(`${base}/health`)).json(), { status: "ok" });
});

test("404s unknown paths", async () => {
  assert.equal((await fetch(`${base}/nope`)).status, 404);
});

test("home page includes the theme toggle", async () => {
  const html = await (await fetch(`${base}/`)).text();
  assert.match(html, /<button id="theme-toggle"/);
});
