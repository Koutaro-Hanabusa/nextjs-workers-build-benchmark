import Link from "next/link";

export default function Home() {
  return (
    <main>
      <h1>Static page</h1>
      <Link href="/dynamic">Dynamic page</Link>
      <Link href="/posts/hello">Post</Link>
    </main>
  );
}
