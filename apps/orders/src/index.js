import http from "node:http";
import { log } from "@repo/shared";

const PORT = process.env.PORT || 3000;
const SERVICE = "orders";

const orders = [
    { id: 1, item: "Keyboard", qty: 2 },
    { id: 2, item: "Monitor", qty: 1 },
];

const server = http.createServer((req, res) => {
    res.setHeader("Content-Type", "application/json");
    if (req.url === "/health") {
        res.writeHead(200);
        return res.end(JSON.stringify({ status: "ok", service: SERVICE }));
    }
    if (req.url === "/orders") {
        log(SERVICE, "returning orders list");
        res.writeHead(200);
        return res.end(JSON.stringify({ service: SERVICE, orders }));
    }
    res.writeHead(404);
    res.end(JSON.stringify({ error: "not found" }));
});

server.listen(PORT, () => log(SERVICE, `listening on ${PORT}`));