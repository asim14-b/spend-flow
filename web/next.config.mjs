/** @type {import('next').NextConfig} */
const nextConfig = {
  // Emit a self-contained server bundle (.next/standalone) for a small Docker image.
  output: "standalone",
  // The Material Symbols icon font is loaded via a runtime <link> to Google's
  // CDN; disable Next's build-time stylesheet optimization so the build doesn't
  // need to reach fonts.googleapis.com. Text fonts are self-hosted via next/font/local.
  optimizeFonts: false,
};

export default nextConfig;
