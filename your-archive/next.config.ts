import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  cacheComponents: true,
  partialPrefetching: true,
  // Home page: the admin address (e.g. your-archive-admin.vercel.app or admin.yourdomain.com)
  // opens the admin sign-in; every other address opens the customer landing page.
  async rewrites() {
    const adminHost = { type: "host" as const, value: "(.+-admin\\.vercel\\.app|admin\\..+)" };
    return {
      beforeFiles: [
        { source: "/", has: [adminHost], destination: "/admin-sign-in.html" },
        { source: "/", missing: [adminHost], destination: "/landingPage.html" },
      ],
    };
  },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
