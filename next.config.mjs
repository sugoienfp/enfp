/** @type {import('next').NextConfig} */
const nextConfig = {
  async redirects() {
    return [
      {
        source: '/ai',
        destination: '/survey/ai-agi',
        permanent: false,
      },
    ];
  },
};

export default nextConfig;
