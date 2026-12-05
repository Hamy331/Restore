import { useState } from 'react';
import { Alert, Button, Form, Input, Modal, Popconfirm, Segmented, Select, Space, Table, Tag, message } from 'antd';
import { Session, errorText } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { Panel } from '../../shared/ui/Panel';
import { UploadedImage } from '../../shared/ui/UploadedImage';

type PosterStatus = 'PENDING' | 'APPROVED' | 'REJECTED' | 'STOPPED';
type Poster = {
  id: string;
  title: string;
  imageUrl: string;
  status: PosterStatus;
  /** Trạng thái hiển thị: thêm SCHEDULED / RUNNING / ENDED cho poster đã duyệt */
  state: string;
  startsAt: string;
  endsAt: string;
  days: number;
  priceCredits: number;
  rejectReason: string | null;
  rejectNote: string | null;
  reviewedAt: string | null;
  createdAt: string;
  /** Gửi kèm khi duyệt / từ chối: Đối tác sửa poster sau khi tải thì backend trả 409 ADMIN_STALE */
  updatedAt: string;
  listing: { id: string; title: string; image: string | null; available: boolean } | null;
  partner: {
    id: string;
    email: string;
    fullName: string;
    businessName: string | null;
    applicationStatus: string | null;
  };
};
type Overview = { pendingCount: number; items: Poster[] };
type RejectFields = { reason: string; note?: string };

const statusLabels: Record<PosterStatus, string> = {
  PENDING: 'Chờ duyệt',
  APPROVED: 'Đã duyệt',
  REJECTED: 'Đã từ chối',
  STOPPED: 'Đã dừng',
};
const stateLabels: Record<string, { label: string; color: string }> = {
  PENDING: { label: 'Chờ duyệt', color: 'gold' },
  SCHEDULED: { label: 'Đã lên lịch', color: 'blue' },
  RUNNING: { label: 'Đang chạy', color: 'green' },
  ENDED: { label: 'Đã kết thúc', color: 'default' },
  REJECTED: { label: 'Đã từ chối', color: 'red' },
  STOPPED: { label: 'Đã dừng', color: 'default' },
};
/** Khớp REJECT_REASONS ở backend (partners/poster.rules.ts) */
const rejectReasons: Record<string, string> = {
  WRONG_SIZE: 'Sai kích thước ảnh (cần 2:1, 1200×600)',
  MISLEADING_PRICE: 'Giá hoặc ưu đãi gây hiểu lầm',
  BRAND_MISUSE: 'Dùng logo, thương hiệu không thuộc Đối tác',
  PROHIBITED: 'Nội dung bị cấm',
  TOO_MUCH_TEXT: 'Quá nhiều chữ trên ảnh',
  OTHER: 'Lý do khác (ghi rõ)',
};

const dateText = (value: string | null) => (value ? new Date(value).toLocaleDateString('vi-VN') : '—');

/**
 * Duyệt poster quảng cáo Đối tác thuê trên banner trang chủ (sau banner admin, nhãn "Tài trợ"), đầu mục Đối Tác RoundStore và
 * trang cá nhân Đối tác. Duyệt thì xu đã giữ tiêu hẳn; từ chối thì hoàn xu cho Đối tác.
 */
export function PartnerPosters({ session }: { session: Session }) {
  const [status, setStatus] = useState<PosterStatus | 'ALL'>('PENDING');
  const { data, error, reload } = useResource<Overview>(session, '/admin/partner-posters?status=' + status);
  const [busy, setBusy] = useState('');
  const [rejecting, setRejecting] = useState<Poster>();
  const [rejectError, setRejectError] = useState('');
  const [form] = Form.useForm<RejectFields>();
  const reason = Form.useWatch('reason', form);

  async function moderate(poster: Poster, action: 'approve' | 'remove') {
    if (busy) return;
    setBusy(poster.id);
    try {
      await session.call(
        `/admin/partner-posters/${encodeURIComponent(poster.id)}/${action}`,
        action === 'approve' ? { updatedAt: poster.updatedAt } : {},
      );
      message.success(action === 'approve' ? 'Đã duyệt poster, Đối tác sẽ nhận được thông báo.' : 'Đã gỡ poster.');
    } catch (err) {
      message.error(errorText(err));
    } finally {
      setBusy('');
      reload();
    }
  }

  async function reject(values: RejectFields) {
    if (!rejecting || busy) return;
    setBusy(rejecting.id);
    setRejectError('');
    try {
      const note = values.note?.trim();
      await session.call(`/admin/partner-posters/${encodeURIComponent(rejecting.id)}/reject`, {
        reason: values.reason,
        ...(note ? { note } : {}),
        updatedAt: rejecting.updatedAt,
      });
      message.success('Đã từ chối poster và hoàn xu, Đối tác sẽ nhận được lý do.');
      setRejecting(undefined);
      reload();
    } catch (err) {
      setRejectError(errorText(err));
    } finally {
      setBusy('');
    }
  }

  const pending = data?.pendingCount ?? 0;
  return (
    <>
      <Panel
        title="Poster Đối tác"
        detail={
          data
            ? pending
              ? `${pending} poster đang chờ duyệt. Poster đang chờ vẫn giữ chỗ trang chủ, hãy xử lý sớm.`
              : 'Không còn poster nào chờ duyệt.'
            : 'Poster quảng cáo do Đối tác thuê'
        }
        action={
          <Segmented
            value={status}
            onChange={(value) => setStatus(value as PosterStatus | 'ALL')}
            options={[
              { value: 'PENDING', label: `Chờ duyệt${pending ? ` (${pending})` : ''}` },
              { value: 'APPROVED', label: 'Đã duyệt' },
              { value: 'REJECTED', label: 'Đã từ chối' },
              { value: 'STOPPED', label: 'Đã dừng' },
              { value: 'ALL', label: 'Tất cả' },
            ]}
          />
        }
      >
        {error ? (
          <Failure error={error} reload={reload} />
        ) : (
          <Table<Poster>
            rowKey="id"
            loading={!data}
            dataSource={data?.items}
            pagination={false}
            scroll={{ x: 1050 }}
            locale={{ emptyText: status === 'PENDING' ? 'Không có poster nào chờ duyệt.' : 'Chưa có poster.' }}
            columns={[
              {
                title: 'Poster',
                width: 220,
                render: (_, poster) => <UploadedImage session={session} path={poster.imageUrl} alt={poster.title} />,
              },
              {
                title: 'Nội dung',
                render: (_, poster) => (
                  <Space orientation="vertical" size={2}>
                    <b>{poster.title}</b>
                    {poster.listing ? (
                      <span>
                        Mở tin: {poster.listing.title}
                        {!poster.listing.available && <Tag color="orange" style={{ marginLeft: 6 }}>Tin không còn hiển thị</Tag>}
                      </span>
                    ) : (
                      <span className="muted">Mở trang cá nhân Đối tác</span>
                    )}
                    <small className="muted">Gửi lúc {new Date(poster.createdAt).toLocaleString('vi-VN')}</small>
                  </Space>
                ),
              },
              {
                title: 'Đối tác',
                render: (_, poster) => (
                  <Space orientation="vertical" size={2}>
                    <b>{poster.partner.businessName ?? poster.partner.fullName}</b>
                    <span>
                      {poster.partner.fullName} · {poster.partner.email}
                    </span>
                    {poster.partner.applicationStatus !== 'APPROVED' && <Tag color="orange">Không còn là Đối tác</Tag>}
                  </Space>
                ),
              },
              {
                title: 'Lịch chạy',
                width: 190,
                render: (_, poster) => (
                  <Space orientation="vertical" size={2}>
                    <span>
                      {dateText(poster.startsAt)} – {dateText(poster.endsAt)}
                    </span>
                    <small className="muted">
                      Gói {poster.days} ngày · {poster.priceCredits} xu
                    </small>
                  </Space>
                ),
              },
              {
                title: 'Trạng thái',
                width: 190,
                render: (_, poster) => {
                  const state = stateLabels[poster.state] ?? { label: statusLabels[poster.status], color: 'default' };
                  return (
                    <Space orientation="vertical" size={2}>
                      <Tag color={state.color}>{state.label}</Tag>
                      {poster.rejectReason && (
                        <small>
                          {rejectReasons[poster.rejectReason] ?? poster.rejectReason}
                          {poster.rejectNote ? `: ${poster.rejectNote}` : ''}
                        </small>
                      )}
                    </Space>
                  );
                },
              },
              {
                title: 'Thao tác',
                width: 190,
                render: (_, poster) =>
                  poster.status === 'PENDING' ? (
                    <Space>
                      <Popconfirm
                        title="Duyệt poster này?"
                        description="Poster chạy theo lịch Đối tác đã đặt, xu đã giữ được tính."
                        okText="Duyệt"
                        cancelText="Hủy"
                        onConfirm={() => moderate(poster, 'approve')}
                      >
                        <Button type="primary" loading={busy === poster.id} disabled={!!busy}>
                          Duyệt
                        </Button>
                      </Popconfirm>
                      <Button
                        danger
                        disabled={!!busy}
                        onClick={() => {
                          form.resetFields();
                          setRejectError('');
                          setRejecting(poster);
                        }}
                      >
                        Từ chối
                      </Button>
                    </Space>
                  ) : ['SCHEDULED', 'RUNNING'].includes(poster.state) ? (
                    <Popconfirm title="Gỡ poster khỏi lịch chạy?" description="Poster ngừng hiển thị. Xu đã thanh toán sẽ không được hoàn."
                      okText="Gỡ poster" cancelText="Hủy" onConfirm={() => moderate(poster, 'remove')}>
                      <Button danger disabled={!!busy}>Gỡ poster</Button>
                    </Popconfirm>
                  ) : (
                    <span className="muted">{poster.reviewedAt ? `Xử lý ${dateText(poster.reviewedAt)}` : '—'}</span>
                  ),
              },
            ]}
          />
        )}
      </Panel>
      <Modal
        title={rejecting ? `Từ chối poster “${rejecting.title}”` : 'Từ chối poster'}
        open={!!rejecting}
        okText="Từ chối"
        okButtonProps={{ danger: true, loading: !!busy }}
        cancelText="Hủy"
        onOk={() => form.submit()}
        onCancel={() => setRejecting(undefined)}
        destroyOnHidden
      >
        <Form layout="vertical" form={form} onFinish={reject} disabled={!!busy}>
          <Form.Item name="reason" label="Lý do" rules={[{ required: true, message: 'Chọn lý do từ chối.' }]}>
            <Select options={Object.entries(rejectReasons).map(([value, label]) => ({ value, label }))} />
          </Form.Item>
          <Form.Item
            name="note"
            label="Ghi chú cho Đối tác"
            rules={[
              { required: reason === 'OTHER', whitespace: true, message: 'Hãy ghi rõ lý do.' },
              { max: 300, message: 'Tối đa 300 ký tự.' },
            ]}
          >
            <Input.TextArea rows={3} placeholder={reason === 'OTHER' ? 'Bắt buộc khi chọn lý do khác' : 'Không bắt buộc'} />
          </Form.Item>
          <Alert
            type="info"
            title="Từ chối thì hoàn đủ xu và nhả chỗ trang chủ. Bị từ chối 3 lần trong 30 ngày, Đối tác bị khóa đặt poster 7 ngày."
            className="notice"
          />
          {rejectError && <Alert type="error" title={rejectError} className="notice" />}
        </Form>
      </Modal>
    </>
  );
}
