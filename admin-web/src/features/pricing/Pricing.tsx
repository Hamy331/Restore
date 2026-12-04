import { Tabs } from 'antd';
import { Session } from '../../shared/api/session';
import { BusinessPlans } from './BusinessPlans';
import { ProfessionalSettings } from './ProfessionalSettings';
import { QuotaGroups } from './QuotaGroups';
import { ServicePrices } from './ServicePrices';

/** Gói và giá bán theo chính sách người bán: gói Business, người bán Professional, giá dịch vụ, hạn mức đăng tin */
export function Pricing({ session }: { session: Session }) {
  return (
    <Tabs
      defaultActiveKey="business"
      destroyOnHidden
      items={[
        { key: 'business', label: 'Gói Business', children: <BusinessPlans session={session} /> },
        { key: 'professional', label: 'Professional & poster', children: <ProfessionalSettings session={session} /> },
        { key: 'prices', label: 'Giá dịch vụ', children: <ServicePrices session={session} /> },
        { key: 'quota', label: 'Hạn mức đăng tin', children: <QuotaGroups session={session} /> },
      ]}
    />
  );
}
