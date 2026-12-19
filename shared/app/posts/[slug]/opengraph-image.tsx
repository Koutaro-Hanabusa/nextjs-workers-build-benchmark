import { ImageResponse } from "next/og";

export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

// No generateStaticParams, so this is drawn per request and @vercel/og ships with the server.
export default async function Image({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  return new ImageResponse(
    <div style={{ display: "flex", fontSize: 96, width: "100%", height: "100%", alignItems: "center", justifyContent: "center" }}>
      {slug}
    </div>,
    size,
  );
}
