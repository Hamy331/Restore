import { Drawer, Space, Table, Tag, Typography } from 'antd';
import { Session } from '../../shared/api/session';
import { usePage } from '../../shared/api/usePage';
import { Failure } from '../../shared/ui/Failure';
import { actions as auditActions } from '../audit/auditLabels';
import { ListingPhoto, listingStatus } from '../listings/ListingDetails';
import { MemberLink } from '../members/MemberLink';
import { ranges, verdictLabel, type AiOverride, type AiRange } from './aiTypes';

const time = (value: string) =>
  new Intl.DateTimeFormat('vi-VN', { dateStyle: 'short', timeStyle: 'short', timeZone: 'Asia/Ho_Chi_Minh' }).format(
    new Date(value),
  );

/**
 * Tin admin quyết định ngược AI: AI thấy bình thường mà admin từ chối / gỡ, hoặc AI nghi hàng cấm mà admin vẫn duyệt.
 * Dùng để xem AI hay sai ở đâu trước khi tin tưởng tự duyệt nhiều hơn.
 */
export function ReviewOverrides({ session, range, onClose }: { session: Session; range: AiRange; onClose: () => void }) {
  const { data, error, reload, pagination } = usePage<AiOverride>(session, '/admin/ai/review-overrides?range=' + range);
  return (
    <Drawer
      open
      size="large"
      title={`Admin quyết định ngược AI · ${ranges.find((r) => r.value === range)?.label} qua`}
      onClose={onClose}
    >
      {error ? (
        <Failure error={error} reload={reload} />
      ) : (
        <Table<AiOverride>
          rowKey="id"
          loading={!data}
          dataSource={data?.items}
          pagination={pagination}
          scroll={{ x: 720 }}
          locale={{ emptyText: 'Không có lần nào admin quyết định ngược AI' }}
          columns={[
            {
              title: 'Tin đăng',
              width: 230,
              render: (_, r) => (
                <Space orientation="vertical" size={4}>
                  {r.image && <ListingPhoto session={session} path={r.image} index={0} />}
                  <b>{r.title ?? 'Tin đã bị xoá'}</b>
                  {r.status ? (
                    <small>{listingStatus[r.status] ?? r.status}</small>
                  ) : (
                    <small className="warm">Tin đã bị xoá</small>
                  )}
                </Space>
              ),
            },
            {
              title: 'AI kết luận',
              render: (_, r) => (
                <Space orientation="vertical" size={4}>
                  <Tag color={verdictLabel[r.aiVerdict]?.color}>{verdictLabel[r.aiVerdict]?.label ?? r.aiVerdict}</Tag>
                  {r.aiReason && <Typography.Text type="secondary">{r.aiReason}</Typography.Text>}
                </Space>
              ),
            },
            {
              title: 'Admin quyết định',
              render: (_, r) => (
                <Space orientation="vertical" size={4}>
                  <Tag color={r.aiVerdict === 'OK' ? 'red' : 'green'}>{auditActions[r.action] ?? r.action}</Tag>
                  {r.reason && <span>{r.reason}</span>}
                  <small>
                    {r.actor ? <MemberLink person={r.actor} /> : 'Không rõ người duyệt'} · {time(r.createdAt)}
                  </small>
                </Space>
              ),
            },
          ]}
        />
      )}
    </Drawer>
  );
}
