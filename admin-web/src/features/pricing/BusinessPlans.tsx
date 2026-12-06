import { useState } from 'react';
import { Button, Form, Switch, Table, Tag } from 'antd';
import { Session } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { EditDialog } from '../../shared/ui/EditDialog';
import { Failure } from '../../shared/ui/Failure';
import { NumberField, PackageName, PriceField, vnd } from '../commerce/PackageFields';
import { multiplier, type BusinessPlan } from './pricingTypes';

type Fields = Omit<BusinessPlan, 'id' | 'tier'>;

const percent = (value: number) => value + '%';

/** Gói Business: giá tháng / năm, hệ số lượt đăng, ngày hiển thị, bản nháp, % giảm dịch vụ */
export function BusinessPlans({ session }: { session: Session }) {
  const { data, error, reload } = useResource<BusinessPlan[]>(session, '/admin/store-packages');
  const [row, edit] = useState<BusinessPlan>();
  if (error) return <Failure error={error} reload={reload} />;
  const free = row?.tier === 'PERSONAL';
  return (
    <>
      <Table<BusinessPlan>
        rowKey="id"
        dataSource={data}
        loading={!data}
        pagination={false}
        scroll={{ x: 900 }}
        columns={[
          {
            title: 'Gói',
            dataIndex: 'name',
            render: (name: string, r) => (
              <>
                {name} {!r.active && <Tag>Ngừng bán</Tag>}
              </>
            ),
          },
          { title: 'Phí tháng', dataIndex: 'monthlyPrice', render: vnd },
          { title: 'Phí năm', dataIndex: 'yearlyPrice', render: vnd },
          { title: 'Hệ số lượt đăng', dataIndex: 'quotaMultiplierPercent', render: multiplier },
          { title: 'Ngày hiển thị', dataIndex: 'displayDays', render: (d: number) => d + ' ngày' },
          { title: 'Bản nháp', dataIndex: 'draftLimit' },
          { title: 'Giảm dịch vụ', dataIndex: 'serviceDiscountPercent', render: percent },
          { title: '', render: (_, r) => <Button onClick={() => edit(r)}>Sửa gói</Button> },
        ]}
      />
      {row && (
        <EditDialog<Fields>
          title={'Sửa gói ' + row.name}
          initialValues={row}
          close={() => edit(undefined)}
          saved={reload}
          save={(v) =>
            session.put('/admin/store-packages/' + encodeURIComponent(row.id), {
              name: v.name.trim(),
              monthlyPrice: String(v.monthlyPrice),
              yearlyPrice: String(v.yearlyPrice),
              quotaMultiplierPercent: v.quotaMultiplierPercent,
              draftLimit: v.draftLimit,
              priorityLevel: v.priorityLevel,
              serviceDiscountPercent: v.serviceDiscountPercent,
              displayDays: v.displayDays,
              active: free ? true : v.active,
            })
          }
        >
          <PackageName />
          <PriceField name="monthlyPrice" label="Phí tháng (đồng)" disabled={free} free={free} />
          <PriceField name="yearlyPrice" label="Phí năm (đồng)" disabled={free} free />
          <NumberField
            name="quotaMultiplierPercent"
            label="Hệ số lượt đăng (%): 100 = ×1, 150 = ×1,5"
            min={0}
            max={1000}
          />
          <NumberField name="displayDays" label="Thời hạn hiển thị ban đầu của tin (ngày)" min={1} max={365} />
          <NumberField name="draftLimit" label="Số bản nháp lưu cùng lúc" min={1} max={1000} />
          <NumberField
            name="serviceDiscountPercent"
            label="Giảm giá dịch vụ (%): đăng thêm, đẩy tin, thêm 15 / 30 ngày hiển thị, Spotlight"
            min={0}
            max={100}
          />
          <NumberField name="priorityLevel" label="Thứ hạng gói (cao hơn = gói lớn hơn)" min={0} max={10} disabled={free} />
          {!free && (
            <Form.Item name="active" label="Đang bán" valuePropName="checked">
              <Switch />
            </Form.Item>
          )}
        </EditDialog>
      )}
    </>
  );
}
