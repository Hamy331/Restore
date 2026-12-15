import { useState } from 'react';
import { Alert, Button, Form, Input, InputNumber, Skeleton, Space, Switch, Table, Typography } from 'antd';
import { DeleteOutlined, PlusOutlined } from '@ant-design/icons';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { Panel } from '../../shared/ui/Panel';
import type { AiConfig, AiPrices } from './aiTypes';

type PriceRow = { model: string; input: number | null; output: number | null };
type Fields = Pick<AiConfig, 'composeEnabled' | 'assistantEnabled' | 'reviewEnabled' | 'usdToVnd'> & { prices: PriceRow[] };

const switches = [
  {
    name: 'composeEnabled',
    label: 'AI soạn tin',
    detail: 'Nút "Soạn bằng AI" khi đăng tin: AI xem ảnh và ghi chú để gợi ý tiêu đề, mô tả, thông tin chi tiết. Tắt thì nút ẩn khỏi app.',
  },
  {
    name: 'assistantEnabled',
    label: 'Trợ lý AI',
    detail: 'Bong bóng và cửa sổ chat RoundStore AI, kèm việc lập chỉ mục tin cho trợ lý tìm kiếm. Tắt thì app ẩn trợ lý.',
  },
  {
    name: 'reviewEnabled',
    label: 'AI duyệt tin',
    detail: 'AI xem ảnh tin chờ duyệt để gắn nhãn nghi hàng cấm tự duyệt tin đơn giản và tự từ chối tin vi phạm rõ ràng. Tắt thì mọi tin chờ admin duyệt tay.',
  },
] as const;

/** Model đã gọi mà chưa có giá đứng đầu (ô trống) để admin điền */
function priceRows(config: AiConfig): PriceRow[] {
  return config.models.map((model) => ({
    model,
    input: config.prices[model]?.input ?? null,
    output: config.prices[model]?.output ?? null,
  }));
}

/** Dòng đã điền đủ hai giá; dòng bỏ trống bị bỏ qua */
export function toPrices(rows: PriceRow[]): AiPrices {
  return Object.fromEntries(
    rows
      .filter((row) => row.model?.trim() && row.input != null && row.output != null)
      .map((row) => [row.model.trim(), { input: row.input!, output: row.output! }]),
  );
}

/** Công tắc AI, tỉ giá USD, bảng giá theo model (USD cho 1 triệu token) */
export function AiSettings({ session }: { session: Session }) {
  const { data, error, reload } = useResource<AiConfig>(session, '/admin/ai/config');
  const [form] = Form.useForm<Fields>();
  const [state, setState] = useState<{ busy?: boolean; error?: string; saved?: boolean }>({});
  if (error) return <Failure error={error} reload={reload} />;
  if (!data) return <Skeleton active />;
  async function save({ prices, ...values }: Fields) {
    setState({ busy: true });
    try {
      await session.put('/admin/ai/config', { ...values, prices: toPrices(prices) });
      setState({ saved: true });
      reload();
    } catch (err) {
      setState({ error: errorText(err) });
    }
  }
  return (
    <Form<Fields>
      form={form}
      layout="vertical"
      initialValues={{ ...data, prices: priceRows(data) }}
      disabled={state.busy}
      onFinish={save}
      onValuesChange={() => state.saved && setState({})}
      className="ai-settings"
    >
      {!data.aiConfigured && (
        <Alert
          type="warning"
          className="notice"
          title="Máy chủ chưa bật AI (AI_ENABLED hoặc GEMINI_API_KEY trong .env), nên mọi tính năng AI đang tắt bất kể công tắc dưới đây."
        />
      )}
      <Panel title="Công tắc" detail="App đọc lại khi mở hoặc quay lại app; máy chủ áp dụng trong tối đa 30 giây">
        <div className="ai-switches">
          {switches.map((item) => (
            <div key={item.name} className="ai-switch">
              <div>
                <b>{item.label}</b>
                <p>{item.detail}</p>
              </div>
              <Form.Item name={item.name} valuePropName="checked" noStyle>
                <Switch aria-label={item.label} />
              </Form.Item>
            </div>
          ))}
        </div>
      </Panel>
      <Panel title="Chi phí" detail="Giá mới áp dụng cho lượt gọi từ lúc lưu; lượt gọi cũ giữ chi phí đã tính">
        <div className="ai-prices">
          <Form.Item
            name="usdToVnd"
            label="Tỉ giá (đồng cho 1 USD)"
            rules={[{ required: true, type: 'integer', min: 1000, max: 100000, message: 'Từ 1.000 đến 100.000' }]}
          >
            <InputNumber style={{ width: 200 }} min={1000} max={100000} step={100} />
          </Form.Item>
          <Typography.Paragraph type="secondary">
            Giá USD cho 1 triệu token, xem trên trang giá của Google AI. Token suy nghĩ tính theo giá trả lời. Bỏ trống
            cả dòng thì model đó tính 0đ.
          </Typography.Paragraph>
          <Form.List name="prices">
            {(fields, { add, remove }) => (
              <>
                <Table
                  rowKey="key"
                  size="small"
                  pagination={false}
                  dataSource={fields}
                  scroll={{ x: 560 }}
                  locale={{ emptyText: 'Chưa có model nào. Thêm model đang dùng để tính chi phí.' }}
                  columns={[
                    {
                      title: 'Model',
                      render: (_, field) => (
                        <Form.Item
                          name={[field.name, 'model']}
                          noStyle
                          rules={[{ required: true, pattern: /^[\w.:/-]{1,100}$/ }]}
                        >
                          <Input aria-label="Tên model" placeholder="gemini-2.5-flash" />
                        </Form.Item>
                      ),
                    },
                    {
                      title: 'Đầu vào (USD)',
                      width: 150,
                      render: (_, field) => (
                        <Form.Item name={[field.name, 'input']} noStyle>
                          <InputNumber
                            aria-label={`Giá đầu vào ${form.getFieldValue(['prices', field.name, 'model']) ?? ''}`}
                            min={0}
                            max={1000}
                            step={0.01}
                            style={{ width: '100%' }}
                          />
                        </Form.Item>
                      ),
                    },
                    {
                      title: 'Trả lời (USD)',
                      width: 150,
                      render: (_, field) => (
                        <Form.Item name={[field.name, 'output']} noStyle>
                          <InputNumber
                            aria-label={`Giá trả lời ${form.getFieldValue(['prices', field.name, 'model']) ?? ''}`}
                            min={0}
                            max={1000}
                            step={0.01}
                            style={{ width: '100%' }}
                          />
                        </Form.Item>
                      ),
                    },
                    {
                      title: '',
                      width: 52,
                      render: (_, field) => (
                        <Button
                          type="text"
                          aria-label="Bỏ model"
                          icon={<DeleteOutlined />}
                          onClick={() => remove(field.name)}
                        />
                      ),
                    },
                  ]}
                />
                <Button
                  className="notice"
                  icon={<PlusOutlined />}
                  onClick={() => add({ model: '', input: null, output: null })}
                >
                  Thêm model
                </Button>
              </>
            )}
          </Form.List>
        </div>
      </Panel>
      {state.error && <Alert type="error" title={state.error} className="notice" />}
      {state.saved && <Alert type="success" title="Đã lưu cấu hình AI." className="notice" />}
      <Space>
        <Button type="primary" htmlType="submit" loading={state.busy}>
          Lưu cấu hình AI
        </Button>
      </Space>
    </Form>
  );
}
