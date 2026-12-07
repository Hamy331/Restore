import { useState } from 'react';
import { Alert, Button, Form, Input, Modal, Popconfirm, Segmented, Select, Space, Table, Tag, message } from 'antd';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { dateTime } from '../../shared/dateTime';
import { Failure } from '../../shared/ui/Failure';
import { Panel } from '../../shared/ui/Panel';
import { UploadedImage } from '../../shared/ui/UploadedImage';

type Status = 'PENDING' | 'APPROVED' | 'REJECTED' | 'EXPIRED';
/**
 * Trạng thái thực tế: hồ sơ đã duyệt mà thiếu Professional hoặc gói Business trả phí còn hạn thì SUSPENDED (còn hạn bổ sung tới
 * graceEndsAt) hoặc EXPIRED khi quá hạn
 */
type State = Status | 'SUSPENDED';
export type PartnerApplication = {
  id: string;
  status: Status;
  state: State;
  /** Hạn chót bổ sung Professional / gói Business để giữ tư cách Đối tác (chỉ khi SUSPENDED) */
  graceEndsAt: string | null;
  businessName: string;
  taxCode: string;
  documentUrls: string[];
  warrantyMonths: number;
  returnDays: number;
  termsVersion: string;
  submittedAt: string;
  reviewedAt: string | null;
  rejectNote: string | null;
  approvedAt: string | null;
  user: {
    id: string;
    email: string;
    fullName: string;
    username: string;
    phone: string | null;
    phoneVerified: boolean;
    status: string;
    professionalUntil: string | null;
    /** Gói Business trả phí đang dùng (null = gói Miễn phí) */
    businessTier: 'BASIC' | 'GROWING' | 'PRO' | null;
    businessUntil: string | null;
  };
};
type Overview = { pendingCount: number; items: PartnerApplication[] };
type Decision = { item: PartnerApplication; action: 'reject' | 'revoke' };

const stateTags: Record<State, { label: string; color: string }> = {
  PENDING: { label: 'Chờ duyệt', color: 'gold' },
  APPROVED: { label: 'Đối tác', color: 'green' },
  SUSPENDED: { label: 'Tạm ẩn (thiếu Professional hoặc gói Business)', color: 'orange' },
  REJECTED: { label: 'Đã từ chối', color: 'red' },
  EXPIRED: { label: 'Hết hạn', color: 'default' },
};
const tierNames = { BASIC: 'Basic', GROWING: 'Growing', PRO: 'Pro' } as const;
const presetReasons = [
  'Ảnh giấy phép kinh doanh bị mờ, mất góc hoặc không đọc được.',
  'Tên doanh nghiệp / hộ kinh doanh không khớp với giấy phép.',
  'Mã số thuế không khớp với giấy phép hoặc doanh nghiệp đã ngừng hoạt động.',
  'Ngành nghề trên giấy phép không phù hợp với mặt hàng đang bán.',
];
const revokeReasons = [
  'Không bảo hành / đổi trả như chính sách đã cam kết.',
  'Bán hàng giả, hàng nhái hoặc không đúng mô tả nhiều lần.',
  'Thông tin giấy phép kinh doanh không còn hiệu lực.',
];

/** Duyệt hồ sơ Đối tác RoundStore: người bán Professional gửi giấy phép kinh doanh, mã số thuế và chính sách bảo hành / đổi trả */
export function PartnerApplications({ session }: { session: Session }) {
  const [status, setStatus] = useState<Status | 'ALL'>('PENDING');
  const { data, error, reload } = useResource<Overview>(session, '/admin/partner-applications?status=' + status);
  const [busy, setBusy] = useState('');
  const [deciding, setDeciding] = useState<Decision>();
  const [dialogError, setDialogError] = useState('');
  const [form] = Form.useForm<{ note: string }>();

  async function send(item: PartnerApplication, action: 'approve' | 'reject' | 'revoke', body: object | undefined, done: string) {
    if (busy) return;
    setBusy(item.id);
    setDialogError('');
    try {
      await session.call(`/admin/partner-applications/${encodeURIComponent(item.id)}/${action}`, body ?? {});
      message.success(done);
      setDeciding(undefined);
      reload();
    } catch (err) {
      if (action === 'approve') message.error(errorText(err));
      else setDialogError(errorText(err));
    } finally {
      setBusy('');
    }
  }

  const open = (item: PartnerApplication, action: Decision['action']) => {
    setDialogError('');
    form.resetFields();
    setDeciding({ item, action });
  };

  const pending = data?.pendingCount ?? 0;
  const revoking = deciding?.action === 'revoke';
  return (
    <>
      <Panel
        title="Hồ sơ Đối tác"
        detail={
          data
            ? pending
              ? `${pending} hồ sơ đang chờ. Đối chiếu tên và mã số thuế với ảnh giấy phép kinh doanh trước khi duyệt.`
              : 'Không còn hồ sơ nào chờ duyệt.'
            : 'Hồ sơ giấy phép kinh doanh của người bán Professional'
        }
        action={
          <Segmented
            value={status}
            onChange={(value) => setStatus(value as Status | 'ALL')}
            options={[
              { value: 'PENDING', label: `Chờ duyệt${pending ? ` (${pending})` : ''}` },
              { value: 'APPROVED', label: 'Đối tác' },
              { value: 'REJECTED', label: 'Đã từ chối' },
              { value: 'EXPIRED', label: 'Hết hạn' },
              { value: 'ALL', label: 'Tất cả' },
            ]}
          />
        }
      >
        {error ? (
          <Failure error={error} reload={reload} />
        ) : (
          <Table<PartnerApplication>
            rowKey="id"
            loading={!data}
            dataSource={data?.items}
            pagination={false}
            scroll={{ x: 1150 }}
            locale={{ emptyText: status === 'PENDING' ? 'Không có hồ sơ nào chờ duyệt.' : 'Chưa có hồ sơ.' }}
            columns={[
              {
                title: 'Giấy phép kinh doanh',
                width: 280,
                render: (_, item) => (
                  <Space wrap size={6}>
                    {item.documentUrls.length ? (
                      item.documentUrls.map((url, index) => (
                        <UploadedImage key={url} session={session} path={url} alt={`Giấy tờ ${index + 1}`} width={120} />
                      ))
                    ) : (
                      <span className="muted">Không có ảnh</span>
                    )}
                  </Space>
                ),
              },
              {
                title: 'Thông tin trên giấy phép',
                render: (_, item) => (
                  <Space orientation="vertical" size={2}>
                    <b>{item.businessName}</b>
                    <span>Mã số thuế: {item.taxCode}</span>
                    <span>
                      Bảo hành {item.warrantyMonths} tháng · Đổi trả {item.returnDays} ngày
                    </span>
                  </Space>
                ),
              },
              {
                title: 'Người bán',
                width: 260,
                render: (_, item) => (
                  <Space orientation="vertical" size={2}>
                    <b>{item.user.fullName}</b>
                    <small>
                      @{item.user.username} · {item.user.email}
                    </small>
                    <span>
                      {item.user.phone ?? 'Chưa có số'}{' '}
                      {item.user.phoneVerified ? <Tag color="green">Đã xác minh</Tag> : <Tag>Chưa xác minh</Tag>}
                    </span>
                    {item.user.professionalUntil ? (
                      <small>Professional tới {dateTime(item.user.professionalUntil)}</small>
                    ) : (
                      <small className="muted">Chưa là Professional</small>
                    )}
                    {item.user.businessTier && item.user.businessUntil ? (
                      <small>
                        Business {tierNames[item.user.businessTier]} tới {dateTime(item.user.businessUntil)}
                      </small>
                    ) : (
                      <small className="muted">Chưa có gói Business trả phí</small>
                    )}
                    {item.user.status !== 'ACTIVE' && <Tag color="red">Tài khoản {item.user.status}</Tag>}
                  </Space>
                ),
              },
              {
                title: 'Trạng thái',
                width: 220,
                render: (_, item) => (
                  <Space orientation="vertical" size={2}>
                    <Tag color={stateTags[item.state].color}>{stateTags[item.state].label}</Tag>
                    {item.state === 'SUSPENDED' && item.graceEndsAt && (
                      <small>Hạn bổ sung tới {dateTime(item.graceEndsAt)}</small>
                    )}
                    <small className="muted">Gửi lúc {dateTime(item.submittedAt)}</small>
                    {item.approvedAt && item.status === 'APPROVED' && <small>Duyệt {dateTime(item.approvedAt)}</small>}
                    {item.rejectNote && <small>{item.rejectNote}</small>}
                  </Space>
                ),
              },
              {
                title: 'Thao tác',
                width: 190,
                render: (_, item) =>
                  item.status === 'PENDING' ? (
                    <Space>
                      <Popconfirm
                        title="Duyệt hồ sơ này?"
                        description="Người bán nhận nhãn Đối tác, chính sách hiện trên tin và được thuê poster."
                        okText="Duyệt"
                        cancelText="Hủy"
                        onConfirm={() => send(item, 'approve', undefined, 'Đã duyệt Đối tác, người bán sẽ nhận được thông báo.')}
                      >
                        <Button type="primary" loading={busy === item.id} disabled={!!busy}>
                          Duyệt
                        </Button>
                      </Popconfirm>
                      <Button danger disabled={!!busy} onClick={() => open(item, 'reject')}>
                        Từ chối
                      </Button>
                    </Space>
                  ) : item.status === 'APPROVED' ? (
                    <Button danger disabled={!!busy} onClick={() => open(item, 'revoke')}>
                      Thu hồi
                    </Button>
                  ) : (
                    <span className="muted">{item.reviewedAt ? `Xử lý ${dateTime(item.reviewedAt)}` : '—'}</span>
                  ),
              },
            ]}
          />
        )}
      </Panel>
      <Modal
        title={
          deciding
            ? `${revoking ? 'Thu hồi tư cách Đối tác của' : 'Từ chối hồ sơ của'} “${deciding.item.businessName}”`
            : 'Từ chối hồ sơ'
        }
        open={!!deciding}
        okText={revoking ? 'Thu hồi' : 'Từ chối'}
        okButtonProps={{ danger: true, loading: !!busy }}
        cancelText="Hủy"
        onOk={() => form.submit()}
        onCancel={() => setDeciding(undefined)}
        destroyOnHidden
      >
        <Form
          layout="vertical"
          form={form}
          disabled={!!busy}
          onFinish={({ note }) =>
            deciding &&
            send(
              deciding.item,
              deciding.action,
              { note: note.trim() },
              revoking ? 'Đã thu hồi tư cách Đối tác.' : 'Đã từ chối hồ sơ, người bán sẽ nhận được lý do.',
            )
          }
        >
          <Form.Item label="Lý do mẫu">
            <Select
              placeholder="Chọn để điền nhanh"
              options={(revoking ? revokeReasons : presetReasons).map((value) => ({ value, label: value }))}
              onChange={(value: string) => form.setFieldValue('note', value)}
            />
          </Form.Item>
          <Form.Item
            name="note"
            label="Lý do gửi người bán"
            rules={[
              { required: true, whitespace: true, message: 'Hãy ghi lý do.' },
              { max: 300, message: 'Tối đa 300 ký tự.' },
            ]}
          >
            <Input.TextArea rows={3} />
          </Form.Item>
          <Alert
            type="info"
            title={
              revoking
                ? 'Người bán mất nhãn Đối tác, chính sách trên tin và chỗ trong mục Đối Tác RoundStore; poster dừng hết (poster chưa chạy được hoàn xu). Muốn lại phải gửi hồ sơ mới.'
                : 'Người bán bổ sung giấy tờ rồi gửi lại hồ sơ.'
            }
            className="notice"
          />
          {dialogError && <Alert type="error" title={dialogError} className="notice" />}
        </Form>
      </Modal>
    </>
  );
}
