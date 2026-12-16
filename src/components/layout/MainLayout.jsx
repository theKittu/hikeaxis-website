import Header from './Header';
import Footer from './Footer';
import AnnouncementBar from '../home/AnnouncementBar';

import AiMentorWidget from "../common/AiMentorWidget";
export default function MainLayout({
  children,
  settings = null,
  announcements = [],
  onOpenDemoModal,
}) {
  return (
    <div className="flex min-h-screen flex-col bg-white text-brand-navy">
      <AnnouncementBar announcements={announcements} />
      <Header onOpenDemoModal={onOpenDemoModal} />
      <main className="flex-1">{children}</main>
      <Footer settings={settings} />
      <AiMentorWidget/>
    </div>
  );
}