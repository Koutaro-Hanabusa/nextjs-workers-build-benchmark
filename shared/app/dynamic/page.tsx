import { cookies } from "next/headers";

export default async function DynamicPage() {
  const theme = (await cookies()).get("theme")?.value ?? "none";
  return <p>theme cookie: {theme}</p>;
}
