import type { Sidebar } from "./types";

export const guidesSidebar: Sidebar = {
  "/guides": [
    {
      text: "Guides",
      items: [{ text: "Overview", link: "/guides" }],
    },
    {
      text: "Deployment",
      items: [
        { text: "Deploying Contracts", link: "/guides/deploying-contracts" },
        { text: "Browser Wallet Signing", link: "/guides/browser-wallet" },
        {
          text: "Deterministic Deployments (CREATE2)",
          link: "/guides/deterministic-deployments-using-create2",
        },
        {
          text: "Deterministic Deployments (CREATE3)",
          link: "/guides/deterministic-deployments-using-create3",
        },
        { text: "Multi-Chain Deployments", link: "/guides/multi-chain-deployments" },
        { text: "Upgrading Contracts", link: "/guides/upgrading-contracts" },
      ],
    },
    {
      text: "Testing",
      items: [
        { text: "Code Coverage", link: "/guides/coverage" },
        { text: "Fork Testing", link: "/guides/fork-testing" },
        { text: "Fuzz Corpus Workflow", link: "/guides/fuzz-corpus" },
        { text: "Mutation Testing", link: "/guides/mutation-testing" },
        { text: "Property Generation", link: "/guides/forge-properties" },
        { text: "Exploit Search", link: "/guides/forge-exploit" },
        { text: "Invariant Testing", link: "/guides/invariant-testing" },
        { text: "Symbolic Testing", link: "/guides/symbolic-testing" },
        {
          text: "Branching Tree Technique",
          link: "/guides/branching-tree-technique",
        },
      ],
    },
    {
      text: "Scripting",
      items: [
        { text: "HTTP Requests", link: "/guides/http-from-scripts" },
        { text: "Scripts in CI", link: "/guides/script-ci-results" },
      ],
    },
    {
      text: "Networks & Payments",
      items: [
        { text: "Tempo", link: "/guides/tempo" },
        { text: "Tempo Zones", link: "/guides/tempo-zones" },
        { text: "Monad", link: "/guides/monad" },
        { text: "Signing and Paying on Tempo", link: "/guides/tempo-signing" },
      ],
    },
    {
      text: "Debugging & Optimization",
      items: [
        { text: "Debugging Transactions", link: "/guides/debugging-transactions" },
        { text: "Gas Optimization", link: "/guides/gas-optimization" },
        { text: "Stack Too Deep", link: "/guides/stack-too-deep" },
      ],
    },
    {
      text: "Environment",
      items: [
        { text: "Docker & Containers", link: "/guides/docker" },
        { text: "Keeping Secrets Out of Plaintext", link: "/guides/encrypted-env" },
      ],
    },
    {
      text: "Migrations",
      items: [
        { text: "Foundry v1.0", link: "/guides/migrations/foundry-v1" },
        { text: "Migrate from Hardhat", link: "/guides/migrations/hardhat" },
      ],
    },
  ],
};
