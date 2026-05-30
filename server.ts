import index from "./index.html";

const server = Bun.serve({
  port: 4319,
  routes: { "/": index },
  development: { hmr: true, console: true },
});

console.log(`Boomwhacker game running at ${server.url}`);
