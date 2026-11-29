import { useState } from 'react';
import { Alert, Button, Form, Input, Popconfirm, Select, Space, Table, Tag } from 'antd';
import { MinusCircleOutlined, PlusOutlined } from '@ant-design/icons';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { EditDialog } from '../../shared/ui/EditDialog';
import { Failure } from '../../shared/ui/Failure';
import { NumberField } from '../commerce/PackageFields';
import { planLimit, type BusinessPlan, type QuotaGroup, type QuotaGroups as Data, type Subcategory } from './pricingTypes';

type Fields = Omit<QuotaGroup, 'id'> & { id?: string };

/** Nhóm hạn mức đăng tin: hạn mức gốc (gói Miễn phí), chu kỳ cấp lượt, danh mục con; xem trước hạn mức theo từng gói */
export function QuotaGroups({ session }: { session: Session }) {
  const { data, error, reload } = useResource<Data>(session, '/admin/quota-groups');
  const plans = useResource<BusinessPlan[]>(session, '/admin/store-packages');
  const [editor, edit] = useState<{ row?: QuotaGroup }>();
  const [removeError, setRemoveError] = useState('');
  if (error) return <Failure error={error} reload={reload} />;
  const subs = new Map((data?.subcategories ?? []).map((s) => [s.id, s]));
  const label = (id: string) => subs.get(id)?.name ?? id;
  const tiers = (plans.data ?? []).filter((p) => p.active).sort((a, b) => a.priorityLevel - b.priorityLevel);
  async function remove(row: QuotaGroup) {
    setRemoveError('');
    try {
      await session.delete('/admin/quota-groups/' + encodeURIComponent(row.id));
      reload();
    } catch (err) {
      setRemoveError(errorText(err));
    }
  }
  function save(v: Fields) {
    const body = {
      name: v.name.trim(),
      baseLimit: v.baseLimit,
      cycleMonths: v.cycleMonths,
      sortOrder: v.sortOrder ?? 0,
      members: (v.members ?? []).map((m) => ({
        subcategoryId: m.subcategoryId,
        attributeKey: m.attributeKey?.trim() ?? '',
        attributeValue: m.attributeValue?.trim() ?? '',
      })),
    };
    return editor?.row
      ? session.put('/admin/quota-groups/' + encodeURIComponent(editor.row.id), body)
      : session.call('/admin/quota-groups', { id: v.id?.trim(), ...body });
  }
  return (
    <>
      {!!data?.unassigned.length && (
        <Alert
          className="notice"
          type="warning"
          title="Danh mục con chưa thuộc nhóm nào (đăng không giới hạn)"
          description={data.unassigned.map(label).join(', ')}
        />
      )}
      {removeError && <Alert className="notice" type="error" title={removeError} />}
      <Button type="primary" className="notice" onClick={() => edit({})}>
        Thêm nhóm hạn mức
      </Button>
      <Table<QuotaGroup>
        rowKey="id"
        dataSource={data?.groups}
        loading={!data}
        pagination={false}
        scroll={{ x: 1000 }}
        columns={[
          {
            title: 'Nhóm mặt hàng',
            dataIndex: 'name',
            render: (name: string, r) => (
              <>
                <div>{name}</div>
                <Space size={[4, 4]} wrap>
                  {r.members.map((m) => (
                    <Tag key={m.subcategoryId + m.attributeKey + m.attributeValue}>
                      {label(m.subcategoryId)}
                      {m.attributeKey && ` (${m.attributeKey} = ${m.attributeValue})`}
                    </Tag>
                  ))}
                </Space>
              </>
            ),
          },
          {
            title: 'Chu kỳ',
            dataIndex: 'cycleMonths',
            render: (m: number) => (m >= 3 ? '3 tháng' : 'Mỗi tháng'),
          },
          ...tiers.map((plan) => ({
            title: plan.name,
            key: plan.id,
            render: (_: unknown, r: QuotaGroup) => planLimit(r.baseLimit, plan.quotaMultiplierPercent),
          })),
          {
            title: '',
            render: (_, r) => (
              <Space>
                <Button onClick={() => edit({ row: r })}>Sửa</Button>
                <Popconfirm
                  title="Xoá nhóm này?"
                  description="Danh mục con của nhóm sẽ đăng không giới hạn cho tới khi được gán nhóm khác."
                  okText="Xoá"
                  cancelText="Hủy"
                  onConfirm={() => remove(r)}
                >
                  <Button danger>Xoá</Button>
                </Popconfirm>
              </Space>
            ),
          },
        ]}
      />
      {editor && data && (
        <EditDialog<Fields>
          title={editor.row ? 'Sửa nhóm ' + editor.row.name : 'Thêm nhóm hạn mức'}
          save={save}
          close={() => edit(undefined)}
          saved={reload}
          initialValues={editor.row ?? { baseLimit: 1, cycleMonths: 1, sortOrder: (data.groups.length + 1), members: [] }}
        >
          {!editor.row && (
            <Form.Item
              name="id"
              label="Mã nhóm"
              extra="Chữ thường, số và dấu gạch ngang, VD: phu-tung-o-to"
              rules={[{ required: true, pattern: /^[a-z0-9][a-z0-9-]{0,63}$/, message: 'Mã nhóm không hợp lệ.' }]}
            >
              <Input maxLength={64} />
            </Form.Item>
          )}
          <Form.Item name="name" label="Tên nhóm" rules={[{ required: true, min: 2, max: 200 }]}>
            <Input maxLength={200} />
          </Form.Item>
          <NumberField name="baseLimit" label="Hạn mức gốc (gói Miễn phí)" min={0} max={10000} />
          <Form.Item name="cycleMonths" label="Chu kỳ cấp lượt">
            <Select
              options={[
                { value: 1, label: 'Mỗi tháng' },
                { value: 3, label: 'Mỗi 3 tháng (theo quý)' },
              ]}
            />
          </Form.Item>
          <NumberField name="sortOrder" label="Thứ tự hiển thị" min={0} max={1000} />
          <Members subcategories={data.subcategories} />
        </EditDialog>
      )}
    </>
  );
}

/** Danh sách danh mục con của nhóm; thuộc tính (VD part_type = car) để tách riêng một loại trong danh mục con */
function Members({ subcategories }: { subcategories: Subcategory[] }) {
  const byCategory = new Map<string, Subcategory[]>();
  subcategories.forEach((s) => byCategory.set(s.categoryName, [...(byCategory.get(s.categoryName) ?? []), s]));
  const options = [...byCategory.entries()].map(([category, items]) => ({
    label: category,
    options: items.map((s) => ({ value: s.id, label: s.name })),
  }));
  return (
    <Form.Item label="Danh mục con trong nhóm">
      <Form.List name="members">
        {(fields, { add, remove }) => (
          <>
            {fields.map((field) => (
              <Space key={field.key} align="baseline" size={6}>
                <Form.Item name={[field.name, 'subcategoryId']} rules={[{ required: true, message: 'Chọn danh mục con.' }]}>
                  <Select showSearch optionFilterProp="label" options={options} style={{ width: 190 }} placeholder="Danh mục con" />
                </Form.Item>
                <Form.Item name={[field.name, 'attributeKey']}>
                  <Input placeholder="Thuộc tính" aria-label="Thuộc tính (tuỳ chọn)" style={{ width: 110 }} />
                </Form.Item>
                <Form.Item name={[field.name, 'attributeValue']}>
                  <Input placeholder="Giá trị" style={{ width: 90 }} />
                </Form.Item>
                <MinusCircleOutlined aria-label="Bỏ danh mục con" onClick={() => remove(field.name)} />
              </Space>
            ))}
            <Button type="dashed" icon={<PlusOutlined />} onClick={() => add({ attributeKey: '', attributeValue: '' })}>
              Thêm danh mục con
            </Button>
          </>
        )}
      </Form.List>
    </Form.Item>
  );
}
