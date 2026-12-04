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

/** Gói Business: giá tháng / năm, hệ số lượt đăng, ngày hiển thị, các mức giảm giá */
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
        scroll={{ x: 1100 }}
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
          {
            title: 'Ngày hiển thị',
            dataIndex: 'freeDaysPercent',
            render: (p: number) => (p > 100 ? '+' + (p - 100) + '%' : 'Cơ bản'),
          },
          { title: 'Bản nháp', dataIndex: 'draftLimit' },
          { title: 'Giảm đăng thêm', dataIndex: 'extraListingDiscountPercent', render: percent },
          { title: 'Giảm Bump', dataIndex: 'boostDiscountPercent', render: percent },
          { title: 'Giảm Spotlight', dataIndex: 'spotlightDiscountPercent', render: percent },
          { title: 'Giảm gia hạn', dataIndex: 'extendDiscountPercent', render: percent },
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
              dailyListingLimit: v.dailyListingLimit,
              draftLimit: v.draftLimit,
              priorityLevel: v.priorityLevel,
              extraListingDiscountPercent: v.extraListingDiscountPercent,
              boostDiscountPercent: v.boostDiscountPercent,
              spotlightDiscountPercent: v.spotlightDiscountPercent,
              extendDiscountPercent: v.extendDiscountPercent,
              freeDaysPercent: v.freeDaysPercent,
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
          <NumberField
            name="freeDaysPercent"
            label="Ngày hiển thị (% thời hạn cơ bản): 110 = cộng 10%"
            min={100}
            max={300}
          />
          <NumberField name="draftLimit" label="Số bản nháp lưu cùng lúc" min={1} max={1000} />
          <NumberField name="dailyListingLimit" label="Số tin gửi đăng tối đa mỗi ngày" min={1} max={10000} />
          <NumberField name="extraListingDiscountPercent" label="Giảm giá đăng thêm 1 tin (%)" min={0} max={100} />
          <NumberField name="boostDiscountPercent" label="Giảm giá Bump lẻ (%)" min={0} max={100} />
          <NumberField
            name="spotlightDiscountPercent"
            label="Giảm giá Spotlight lẻ (%), khi người bán Professional có hiệu lực"
            min={0}
            max={100}
          />
          <NumberField name="extendDiscountPercent" label="Giảm giá gia hạn hiển thị (%)" min={0} max={100} />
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
