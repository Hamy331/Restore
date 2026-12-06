import { Tabs } from 'antd';
import { useWorkspace } from '../../app/workspace';
import { pickFilter } from '../../app/route';
import { Session } from '../../shared/api/session';
import { Knowledge } from '../knowledge/Knowledge';
import { AiSettings } from './AiSettings';
import { aiPermissions } from './aiTypes';
import { AiUsage } from './AiUsage';

/**
 * Trang AI và kho tri thức: chi phí và hiệu quả (#ai), cấu hình (#ai/settings), kho tri thức (#ai/knowledge).
 * Mỗi tab chỉ hiện với quyền tương ứng: AI cần ai:manage, kho tri thức cần content:manage.
 */
export function Ai({ session }: { session: Session }) {
  const { filter, openSection, can } = useWorkspace();
  const tabs = [
    ...(can(aiPermissions.usage)
      ? [
          {
            key: 'usage',
            label: 'Chi phí và hiệu quả',
            children: (
              <AiUsage session={session} onOpenSettings={() => openSection('ai', 'settings')} />
            ),
          },
          { key: 'settings', label: 'Cấu hình', children: <AiSettings session={session} /> },
        ]
      : []),
    ...(can(aiPermissions.knowledge)
      ? [{ key: 'knowledge', label: 'Kho tri thức', children: <Knowledge session={session} /> }]
      : []),
  ];
  const first = tabs[0]?.key ?? '';
  const tab = pickFilter(
    filter,
    tabs.map((t) => t.key),
    first,
  );
  return (
    <Tabs
      activeKey={tab}
      destroyOnHidden
      onChange={(key) => openSection('ai', key === first ? '' : key)}
      items={tabs}
    />
  );
}
