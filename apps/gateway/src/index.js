import http from "node:http";
import { log
} from "@repo/shared";

const PORT = process.env.PORT || 8080;
const SERVICE = "gateway";
// In ECS this resolves via the Service Connect namespace: http://orders:3000
const ORDERS_URL = process.env.ORDERS_URL || "http://orders:3000";

const server = http.createServer(async (req, res) => {
  res.setHeader("Content-Type",
    "application/json");

  if (req.url === "/health") {
    res.writeHead(200);
    return res.end(JSON.stringify({ status: "ok", service: SERVICE
        }));
    }

  if (req.url === "/") {
    try {
      log(SERVICE, `calling orders at ${ORDERS_URL
            }/orders`);
      const r = await fetch(`${ORDERS_URL
            }/orders`);
      const data = await r.json();
      res.writeHead(200);
      return res.end(JSON.stringify({
        service: SERVICE,
        message: "fetched from orders via the namespace",
        downstream: data,
            }));
        } catch (err) {
      log(SERVICE, `error calling orders: ${err.message
            }`);
      res.writeHead(502);
      return res.end(JSON.stringify({ error: "orders unreachable", detail: err.message
            }));
        }
    }

  res.writeHead(404);
  res.end(JSON.stringify({ error: "not found"
    }));
});

server.listen(PORT, () => log(SERVICE, `listening on ${PORT
}`));