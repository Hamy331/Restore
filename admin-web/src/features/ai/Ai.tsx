import { Tabs } from 'antd';
import { useWorkspace } from '../../app/workspace';
import { pickFilter } from '../../app/route';
import { Session } from '../../shared/api/session';
import { AiSettings } from './AiSettings';
import { AiUsage } from './AiUsage';

/** Trang AI: chi phí và hiệu quả (#ai), cấu hình (#ai/settings) */
export function Ai({ session }: { session: Session }) {
  const { filter, openSection } = useWorkspace();
  const tab = pickFilter(filter, ['usage', 'settings'], 'usage');
  return (
    <Tabs
      activeKey={tab}
      destroyOnHidden
      onChange={(key) => openSection('ai', key === 'usage' ? '' : key)}
      items={[
        {
          key: 'usage',
          label: 'Chi phí và hiệu quả',
          children: <AiUsage session={session} onOpenSettings={() => openSection('ai', 'settings')} />,
        },
        { key: 'settings', label: 'Cấu hình', children: <AiSettings session={session} /> },
      ]}
    />
  );
}
