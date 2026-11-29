import { useMemo, useState } from 'react';
import { Alert, Button, InputNumber, Select, Space, Switch, Table, Typography } from 'antd';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import {
  SERVICE_SECTIONS,
  type Pricing,
  type PricingCategory,
  type ServiceCode,
  type ServicePrice,
} from './pricingTypes';

type Cell = { price: number | null; active: boolean };
const key = (service: ServiceCode, groupId: string) => service + ':' + groupId;
const thousands = (value: number | string | undefined) =>
  value === undefined || value === '' ? '' : String(value).replace(/\B(?=(\d{3})+(?!\d))/g, '.');
const digits = (value: string | undefined) => Number((value ?? '').replace(/\D/g, '')) || 0;

/** Bảng giá dịch vụ theo nhóm ngành (sửa nhiều ô rồi lưu một lần) và nhóm ngành / thời hạn hiển thị của chuyên mục */
export function ServicePrices({ session }: { session: Session }) {
  const { data, error, reload } = useResource<Pricing>(session, '/admin/pricing');
  if (error) return <Failure error={error} reload={reload} />;
  if (!data) return <Table loading />;
  return (
    <Space orientation="vertical" size="large" style={{ width: '100%' }}>
      <PriceTable session={session} data={data} reload={reload} />
      <CategoryTable session={session} data={data} reload={reload} />
    </Space>
  );
}

function PriceTable({ session, data, reload }: { session: Session; data: Pricing; reload: () => void }) {
  const saved = useMemo(() => {
    const map = new Map<string, Cell>();
    data.prices.forEach((p: ServicePrice) =>
      map.set(key(p.service, p.pricingGroupId), { price: Number(p.price), active: p.active }),
    );
    return map;
  }, [data]);
  const [draft, setDraft] = useState<Map<string, Cell>>(new Map());
  const [state, setState] = useState<{ busy?: boolean; error?: string; done?: boolean }>({});
  const cell = (k: string): Cell => draft.get(k) ?? saved.get(k) ?? { price: null, active: true };
  const change = (k: string, next: Partial<Cell>) => {
    setState({});
    setDraft((old) => new Map(old).set(k, { ...cell(k), ...next }));
  };
  const changed = [...draft.entries()].filter(([k, v]) => {
    const before = saved.get(k);
    return v.price !== null && (!before || before.price !== v.price || before.active !== v.active);
  });
  async function save() {
    setState({ busy: true });
    try {
      await session.put('/admin/service-prices', {
        prices: changed.map(([k, v]) => {
          const [service, pricingGroupId] = k.split(':');
          return { service, pricingGroupId, price: String(v.price), active: v.active };
        }),
      });
      setDraft(new Map());
      setState({ done: true });
      reload();
    } catch (err) {
      setState({ error: errorText(err) });
    }
  }
  const rows = SERVICE_SECTIONS.flatMap((section) => [
    { key: section.title, title: section.title, section: true as const },
    ...section.services.map((s) => ({ key: s.code, title: s.label, code: s.code, section: false as const })),
  ]);
  return (
    <div>
      <Typography.Title level={5}>Giá dịch vụ cho 1 tin (trước ưu đãi Business)</Typography.Title>
      <Table
        rowKey="key"
        size="small"
        pagination={false}
        scroll={{ x: 760 }}
        dataSource={rows}
        rowClassName={(r) => (r.section ? 'ant-table-row-section' : '')}
        columns={[
          {
            title: 'Dịch vụ',
            dataIndex: 'title',
            render: (title: string, r) => (r.section ? <strong>{title}</strong> : title),
            onCell: (r) => ({ colSpan: r.section ? data.groups.length + 1 : 1 }),
          },
          ...data.groups.map((group) => ({
            title: group.name,
            key: group.id,
            onCell: (r: (typeof rows)[number]) => ({ colSpan: r.section ? 0 : 1 }),
            render: (_: unknown, r: (typeof rows)[number]) => {
              if (r.section) return null;
              const k = key(r.code, group.id);
              const value = cell(k);
              return (
                <Space>
                  <InputNumber<number>
                    aria-label={r.title + ' – ' + group.name}
                    min={0}
                    max={999_999_999_999}
                    step={1000}
                    value={value.price}
                    formatter={thousands}
                    parser={digits}
                    suffix="đ"
                    onChange={(price) => change(k, { price: price ?? 0 })}
                    style={{ width: 150 }}
                  />
                  <Switch
                    size="small"
                    checked={value.active}
                    checkedChildren="Bán"
                    unCheckedChildren="Tắt"
                    disabled={value.price === null}
                    onChange={(active) => change(k, { active })}
                  />
                </Space>
              );
            },
          })),
        ]}
      />
      <Space className="notice">
        <Button type="primary" disabled={!changed.length} loading={state.busy} onClick={save}>
          {changed.length ? `Lưu ${changed.length} thay đổi` : 'Lưu bảng giá'}
        </Button>
        <Button disabled={!draft.size || state.busy} onClick={() => setDraft(new Map())}>
          Bỏ thay đổi
        </Button>
      </Space>
      {state.error && <Alert type="error" title={state.error} className="notice" />}
      {state.done && <Alert type="success" title="Đã lưu bảng giá. Áp dụng cho giao dịch mới." className="notice" />}
    </div>
  );
}

type CategoryDraft = Pick<PricingCategory, 'pricingGroupId' | 'displayDays' | 'maxDisplayDays'>;

function CategoryTable({ session, data, reload }: { session: Session; data: Pricing; reload: () => void }) {
  const [draft, setDraft] = useState<Record<string, CategoryDraft>>({});
  const [busy, setBusy] = useState<string>();
  const [error, setError] = useState('');
  const value = (c: PricingCategory) => draft[c.id] ?? c;
  const dirty = (c: PricingCategory) => {
    const d = draft[c.id];
    return !!d && (d.pricingGroupId !== c.pricingGroupId || d.displayDays !== c.displayDays || d.maxDisplayDays !== c.maxDisplayDays);
  };
  const change = (c: PricingCategory, next: Partial<CategoryDraft>) =>
    setDraft((old) => ({ ...old, [c.id]: { ...value(c), ...next } }));
  async function save(c: PricingCategory) {
    const d = value(c);
    setBusy(c.id);
    setError('');
    try {
      await session.put('/admin/pricing-categories/' + encodeURIComponent(c.id), {
        pricingGroupId: d.pricingGroupId ?? 'other',
        displayDays: d.displayDays,
        maxDisplayDays: d.maxDisplayDays,
      });
      setDraft(({ [c.id]: _, ...rest }) => rest);
      reload();
    } catch (err) {
      setError(c.name + ': ' + errorText(err));
    } finally {
      setBusy(undefined);
    }
  }
  return (
    <div>
      <Typography.Title level={5}>Nhóm ngành và thời hạn hiển thị của chuyên mục</Typography.Title>
      {error && <Alert type="error" title={error} className="notice" />}
      <Table<PricingCategory>
        rowKey="id"
        size="small"
        pagination={false}
        scroll={{ x: 760 }}
        dataSource={data.categories.filter((c) => c.active)}
        columns={[
          { title: 'Chuyên mục', dataIndex: 'name' },
          {
            title: 'Nhóm ngành tính giá',
            render: (_, c) => (
              <Select
                aria-label={'Nhóm ngành của ' + c.name}
                style={{ width: 200 }}
                value={value(c).pricingGroupId ?? undefined}
                placeholder="Các ngành còn lại"
                options={data.groups.map((g) => ({ value: g.id, label: g.name }))}
                onChange={(pricingGroupId) => change(c, { pricingGroupId })}
              />
            ),
          },
          {
            title: 'Thời hạn cơ bản (ngày)',
            render: (_, c) => (
              <InputNumber
                aria-label={'Thời hạn cơ bản của ' + c.name}
                min={1}
                max={365}
                value={value(c).displayDays}
                onChange={(v) => change(c, { displayDays: v ?? 1 })}
              />
            ),
          },
          {
            title: 'Tối đa sau gia hạn (ngày)',
            render: (_, c) => (
              <InputNumber
                aria-label={'Số ngày tối đa của ' + c.name}
                min={1}
                max={730}
                value={value(c).maxDisplayDays}
                onChange={(v) => change(c, { maxDisplayDays: v ?? 1 })}
              />
            ),
          },
          {
            title: '',
            render: (_, c) => (
              <Button disabled={!dirty(c)} loading={busy === c.id} onClick={() => save(c)}>
                Lưu
              </Button>
            ),
          },
        ]}
      />
    </div>
  );
}
