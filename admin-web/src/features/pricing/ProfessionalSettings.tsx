import { useState } from 'react';
import { Alert, Button, Descriptions, Form } from 'antd';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { NumberField, PriceField, vnd } from '../commerce/PackageFields';
import { type ProfessionalConfig } from './pricingTypes';

type Fields = Omit<ProfessionalConfig, 'updatedAt'>;

/**
 * Cấu hình người bán Professional (phí tháng, số tháng trả trước tối thiểu, % giảm gói Business cho Professional / Đối tác) và poster Đối tác
 * (hạn mức, số chỗ trang chủ, giá gói 3 / 7 / 14 ngày)
 */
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
        <PriceField name="monthlyPrice" label="Phí mỗi tháng (đồng)" free />
        <NumberField name="minMonths" label="Số tháng trả trước tối thiểu (tối đa 12)" min={1} max={12} />
        <NumberField
          name="businessDiscountPercent"
          label="Giảm giá khi người bán Professional mua gói Business (%)"
          min={0}
          max={100}
        />
        <NumberField
          name="partnerBusinessDiscountPercent"
          label="Giảm giá khi Đối tác mua gói Business (%)"
          min={0}
          max={100}
        />
        <h4>Poster Đối tác</h4>
        <NumberField name="posterHomeSlots" label="Số chỗ poster trên banner trang chủ" min={0} max={5} />
        <NumberField name="posterPrice3d" label="Giá gói 3 ngày (xu, 1 xu = 1đ)" min={0} max={100_000_000} />
        <NumberField name="posterPrice7d" label="Giá gói 7 ngày (xu, 1 xu = 1đ)" min={0} max={100_000_000} />
        <NumberField name="posterPrice14d" label="Giá gói 14 ngày (xu, 1 xu = 1đ)" min={0} max={100_000_000} />
        <NumberField name="posterActiveLimit" label="Poster chạy hoặc chờ duyệt cùng lúc (mỗi Đối tác)" min={0} max={2} />
        <NumberField name="posterMonthlyLimit" label="Poster gửi duyệt mỗi tháng (mỗi Đối tác)" min={0} max={4} />
        <Alert type="info" className="notice" title="Giá và hạn mức poster áp dụng từ lần đặt tiếp theo. Đặt số chỗ hoặc một hạn mức bằng 0 để tạm dừng đặt poster. Poster đã duyệt tiếp tục chạy hết lịch." />
        {Number(monthly) > 0 && Number(months) > 0 && (
          <Descriptions size="small" column={1} className="notice">
            <Descriptions.Item label="Thanh toán tối thiểu mỗi lần">
              {vnd(Number(monthly) * Number(months))} / {months} tháng
            </Descriptions.Item>
          </Descriptions>
        )}
        {state.error && <Alert type="error" title={state.error} className="notice" />}
        {state.saved && <Alert type="success" title="Đã lưu. Giá Professional áp dụng cho lần mua mới; giá và hạn mức poster áp dụng cho lần đặt tiếp theo." className="notice" />}
        <Button type="primary" htmlType="submit" loading={state.busy}>
          Lưu cấu hình
        </Button>
      </Form>
    </div>
  );
}
