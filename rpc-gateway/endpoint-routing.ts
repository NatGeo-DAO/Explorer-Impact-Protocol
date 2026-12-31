import express, { Request, Response } from "express";
import { ethers } from "ethers";
import paymasterConfig from "./paymaster-config.json";

const app = express();
app.use(express.json());

const UPSTREAM_RPC =
  process.env.BASE_SEPOLIA_RPC_URL || "https://base.org";
const RESOLVER_ADDRESS = process.env.SUBDOMAIN_RESOLVER_ADDRESS || "";

const RESOLVER_ABI = [
  "function resolve(string label) view returns (address resolvedAddress, string metadataURI, bool active)",
];

const provider = new ethers.JsonRpcProvider(UPSTREAM_RPC);

/**
 * Custom JSON-RPC method: `natgeo_resolveHandle`
 * Resolves human-readable handles (e.g., "okavango.natgeo") to on-chain addresses.
 */
app.post("/rpc", async (req: Request, res: Response) => {
  const { id, jsonrpc, method, params } = req.body;

  try {
    if (method === "natgeo_resolveHandle") {
      const handle: string = params?.[0];
      if (!handle) {
        return res.status(400).json({
          jsonrpc,
          id,
          error: { code: -32602, message: "Missing handle parameter" },
        });
      }

      const resolver = new ethers.Contract(
        RESOLVER_ADDRESS,
        RESOLVER_ABI,
        provider
      );
      const [resolvedAddress, metadataURI, active] = await resolver.resolve(
        handle
      );

      return res.json({
        jsonrpc,
        id,
        result: { handle, resolvedAddress, metadataURI, active },
      });
    }

    // Standard read-only EVM RPC passthrough with policy metadata
    const upstreamResponse = await fetch(UPSTREAM_RPC, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id, jsonrpc, method, params }),
    });

    const data = await upstreamResponse.json();
    return res.json(data);
  } catch (err: any) {
    return res.status(500).json({
      jsonrpc: jsonrpc || "2.0",
      id: id ?? null,
      error: {
        code: -32000,
        message: err?.message || "RPC gateway resolution error",
      },
    });
  }
});

app.get("/health", (_req: Request, res: Response) => {
  res.json({
    status: "ok",
    network: paymasterConfig.network,
    chainId: paymasterConfig.chainId,
  });
});

const PORT = process.env.PORT || 8545;
app.listen(PORT, () => {
  console.log(`Sandbox RPC Gateway listening on port ${PORT}`);
});
