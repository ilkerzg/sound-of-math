import '@fontsource/instrument-serif/latin-400.css';
import '@fontsource/instrument-serif/latin-400-italic.css';
import 'katex/dist/katex.min.css';
import '@fontsource-variable/space-grotesk';
import '@fontsource/ibm-plex-mono/latin-400.css';
import './styles.css';

const title = 'Sound of Math';
const description =
  '216 sound effects, 64 instrument presets, 12 notes and 5 drum patterns. Stereo WAVs and SuperCollider code.';

export const metadata = {
  metadataBase: new URL('https://soundofmath.vercel.app'),
  title,
  description,
  openGraph: { title, description, images: ['/cover.jpg'] },
  twitter: {
    card: 'summary_large_image',
    title,
    description,
    images: ['/cover.jpg'],
  },
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
