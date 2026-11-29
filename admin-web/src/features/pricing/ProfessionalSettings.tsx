import { useState } from 'react';
import { Alert, Button, Descriptions, Form } from 'antd';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { NumberField, PriceField } from '../commerce/PackageFields';
import { vnd, type ProfessionalConfig } from './pricingTypes';

type Fields = Omit<ProfessionalConfig, 'updatedAt'>;

/** Cấu hình Shop Professional: phí tháng, số tháng trả trước tối thiểu, ngày dùng thử, % giảm gói Business */
export function ProfessionalSettings({ session }: { session: Session }) {
  const { data, error, reload } = useResource<ProfessionalConfig>(session, '/admin/professional-config');
  const [form] = Form.useForm<Fields>();
  const [state, setState] = useState<{ busy?: boolean; error?: string; saved?: boolean }>({});
  const monthly = Form.useWatch('monthlyPrice', form);
  const months = Form.useWatch('minMonths', form);
  if (error) return <Failure error={error} reload={reload} />;
  if (!data) return null;
  async function save(values: Fields) {
    setState({ busy: true });
    try {
      await session.put('/admin/professional-config', { ...values, monthlyPrice: String(values.monthlyPrice) });
      setState({ saved: true });
      reload();
    } catch (err) {
      setState({ error: errorText(err) });
    }
  }
  return (
    <div style={{ maxWidth: 520 }}>
      <Form<Fields>
        form={form}
        layout="vertical"
        initialValues={data}
        disabled={state.busy}
        onFinish={save}
        onValuesChange={() => state.saved && setState({})}
      >
        <PriceField name="monthlyPrice" label="Phí mỗi tháng sau dùng thử (đồng)" free />
        <NumberField name="minMonths" label="Số tháng trả trước tối thiểu" min={1} max={36} />
        <NumberField name="trialDays" label="Số ngày dùng thử (mỗi tài khoản một lần)" min={0} max={365} />
        <NumberField
          name="businessDiscountPercent"
          label="Giảm giá khi Shop Professional mua gói Business (%)"
          min={0}
          max={100}
        />
        {Number(monthly) > 0 && Number(months) > 0 && (
          <Descriptions size="small" column={1} className="notice">
            <Descriptions.Item label="Thanh toán tối thiểu mỗi lần">
              {vnd(Number(monthly) * Number(months))} / {months} tháng
            </Descriptions.Item>
          </Descriptions>
        )}
        {state.error && <Alert type="error" title={state.error} className="notice" />}
        {state.saved && <Alert type="success" title="Đã lưu. Áp dụng cho lần dùng thử và trả phí mới." className="notice" />}
        <Button type="primary" htmlType="submit" loading={state.busy}>
          Lưu cấu hình
        </Button>
      </Form>
    </div>
  );
}
