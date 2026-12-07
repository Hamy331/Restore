import { GroupedReports } from './GroupedReports';
import type { ReasonConfig } from './reportTypes';
import { History } from '../audit/History';
import { Alert, Image, Modal, Space, Spin } from 'antd';
import { useEffect, useState } from 'react';
import { Session, feedVideoUrl, mediaSrc } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { DecisionForm, type Action } from '../moderation/DecisionForm';
import { ListingDetails, type Listing } from '../listings/ListingDetails';
import { MemberLink, memberStatus } from '../members/MemberLink';

export type Report = {
  id: string;
  reporterId: string;
  reporter?: { fullName: string; email: string } | null;
  targetId: string;
  targetType: 'USER' | 'LISTING' | 'FEED_POST' | 'REVIEW';
  reason: string;
  evidence: string;
  contactPhone?: string | null;
  contactEmail?: string | null;
  status: string;
  resolution?: string;
  updatedAt: string;
  createdAt: string;
};
type ReportedUser = { fullName: string; email: string; status: string; updatedAt: string };
type ReportedFeedPost = {
  id: string;
  text: string;
  /** Ảnh / video của bài theo thứ tự đăng */
  media: { type: 'IMAGE' | 'VIDEO'; url: string }[];
  createdAt: string;
  updatedAt: string;
  author: { id: string; fullName: string; email?: string; status: string };
};
type ReviewParty = { id: string; fullName: string; email: string; status: string };
type ReportedReview = {
  id: string;
  stars: number;
  comment: string;
  tags: string[];
  fromSeller: boolean;
  publishedAt: string | null;
  removedAt: string | null;
  removedReason: string | null;
  reply: string | null;
  updatedAt: string;
  author: ReviewParty;
  recipient: ReviewParty;
  trade: { title: string; price: string };
};
type Target = Listing | ReportedUser | ReportedFeedPost | ReportedReview;

function FeedPostVideo({ url, index }: { url: string; index: number }) {
  const src = feedVideoUrl(url);
  return src ? (
    <video aria-label={`Video ${index + 1} trong bài viết bị báo cáo`} src={src} controls preload="metadata" width={240} />
  ) : null;
}

function FeedPostImage({ session, url }: { session: Session; url: string }) {
  const [src, setSrc] = useState('');
  useEffect(() => {
    let live = true;
    let release: (() => void) | undefined;
    session
      .feedImage(url.split('/').pop()!)
      .then((image) => {
        if (!live) return;
        const shown = mediaSrc(image);
        release = shown.release;
        setSrc(shown.src);
      })
      .catch(() => undefined);
    return () => {
      live = false;
      release?.();
    };
  }, [session, url]);
  return src ? <Image src={src} alt="Ảnh trong bài viết bị báo cáo" width={240} /> : null;
}

export function Review({
  report,
  session,
  close,
  reload,
}: {
  report: Report;
  session: Session;
  close: () => void;
  reload: () => void;
}) {
  const [busy, setBusy] = useState(false);
  const path = '/admin/reports/' + encodeURIComponent(report.id);
  const target = useResource<Target | null>(session, path + '/target');
  const actions: Action[] = ['DISMISS'];
  if (report.targetType === 'LISTING') {
    if (target.data && 'images' in target.data) {
      actions.push('KEEP');
      if (target.data.status === 'AVAILABLE') actions.push('REMOVE');
    }
  } else if (report.targetType === 'FEED_POST') {
    if (target.data) actions.push('REMOVE');
  } else if (report.targetType === 'REVIEW') {
    if (target.data && 'stars' in target.data) {
      actions.push('KEEP');
      if (!target.data.removedAt) actions.push('REMOVE');
    }
  } else if (target.data && 'email' in target.data && target.data.status !== 'UNVERIFIED') {
    actions.push('WARN');
    if (target.data.status !== 'BANNED') actions.push('SUSPEND', 'BAN');
  }
  return (
    <Modal
      open
      title="Chi tiết báo cáo"
      footer={null}
      onCancel={() => !busy && close()}
      closable={!busy}
      mask={{ closable: false }}
    >
      <p>
        <strong>Lý do báo cáo</strong> · {report.reason}
      </p>
      {report.evidence && (
        <p>
          <strong>Bằng chứng</strong> · {report.evidence}
        </p>
      )}
      <p>
        Người báo cáo ·{' '}
        {report.reporter ? <MemberLink person={report.reporter} /> : report.reporterId}
      </p>
      {(report.contactPhone || report.contactEmail) && (
        <div>
          <strong>Thông tin liên hệ của người báo cáo</strong>
          {report.contactPhone && <p>Điện thoại · {report.contactPhone}</p>}
          {report.contactEmail && <p>Email · {report.contactEmail}</p>}
        </div>
      )}
      <p>Đối tượng · {report.targetId}</p>
      {report.resolution && <p>Kết quả xử lý · {report.resolution}</p>}
      {target.error ? (
        <Failure error={target.error} reload={target.reload} />
      ) : target.data === undefined ? (
        <Spin />
      ) : (
        <>
          {target.data === null ? (
            <Alert title="Đối tượng đã bị xóa." type="warning" />
          ) : 'stars' in target.data ? (
            <>
              <p>
                <strong>Người viết</strong> ·{' '}
                <MemberLink person={target.data.author} /> · {memberStatus[target.data.author.status] ?? target.data.author.status}
              </p>
              <p>
                <strong>Người được đánh giá</strong> ·{' '}
                <MemberLink person={target.data.recipient} /> ({target.data.fromSeller ? 'người mua' : 'người bán'})
              </p>
              <p>
                <strong>Giao dịch</strong> · {target.data.trade.title}
              </p>
              <p>
                <strong>{'★'.repeat(target.data.stars)}{'☆'.repeat(5 - target.data.stars)}</strong>
                {target.data.publishedAt && <> · công khai {new Date(target.data.publishedAt).toLocaleString('vi-VN')}</>}
              </p>
              <p className="post-preview">{target.data.comment || 'Không có nhận xét.'}</p>
              {target.data.tags.length > 0 && <p>Tiêu chí · {target.data.tags.join(', ')}</p>}
              {target.data.reply && <p>Phản hồi của người được đánh giá · {target.data.reply}</p>}
              {target.data.removedAt && (
                <Alert title={'Đã gỡ: ' + (target.data.removedReason ?? '')} type="warning" />
              )}
            </>
          ) : 'images' in target.data ? (
            <ListingDetails session={session} item={target.data} />
          ) : 'text' in target.data ? (
            <>
              <p>
                <strong>Tác giả</strong> ·{' '}
                {target.data.author.email ? (
                  <MemberLink person={{ fullName: target.data.author.fullName, email: target.data.author.email }} />
                ) : (
                  target.data.author.fullName
                )}{' '}
                · {memberStatus[target.data.author.status] ?? target.data.author.status}
              </p>
              <p>
                <strong>Đăng lúc</strong> · {new Date(target.data.createdAt).toLocaleString('vi-VN')}
              </p>
              <p className="post-preview">{target.data.text || 'Bài viết chỉ có ảnh / video.'}</p>
              {!!target.data.media?.length && (
                <Space wrap align="start">
                  {target.data.media.map((item, index) =>
                    item.type === 'VIDEO' ? (
                      <FeedPostVideo key={item.url} url={item.url} index={index} />
                    ) : (
                      <FeedPostImage key={item.url} session={session} url={item.url} />
                    ),
                  )}
                </Space>
              )}
            </>
          ) : (
            <p>
              <MemberLink person={target.data} /> · {memberStatus[target.data.status] ?? target.data.status}
            </p>
          )}
          {report.status === 'OPEN' && (
            <DecisionForm
              actions={actions}
              busy={busy}
              setBusy={setBusy}
              save={(value) =>
                session.call(path + '/resolve', {
                  ...value,
                  updatedAt: report.updatedAt,
                  targetUpdatedAt: target.data?.updatedAt,
                })
              }
              onConflict={reload}
              onSaved={() => {
                close();
                reload();
              }}
            />
          )}
        </>
      )}
    </Modal>
  );
}
export function Reports({ session }: { session: Session }) {
  const [revision, setRevision] = useState(0);
  const [report, select] = useState<Report>();
  const reasons = useResource<{ items: ReasonConfig[] }>(session, '/admin/report-reasons');
  return <>
    {reasons.error && <Failure error={reasons.error} reload={reasons.reload} />}
    <GroupedReports session={session} reasons={reasons.data?.items} revision={revision} review={select} />
    <History key={revision} session={session} type="REPORT" />
    {report && <Review key={report.id} report={report} session={session} close={() => select(undefined)}
      reload={() => { select(undefined); setRevision(value => value + 1); }} />}
  </>;
}
