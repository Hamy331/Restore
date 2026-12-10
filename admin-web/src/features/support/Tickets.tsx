import { useRef, useState } from 'react';
import { Alert, Button, Empty, Image, Input, Pagination, Segmented, Skeleton, Space, Tag, message } from 'antd';
import { useWorkspace } from '../../app/workspace';
import { pickFilter } from '../../app/route';
import { MemberLink } from '../members/MemberLink';
import { ApiError, Session, errorText } from '../../shared/api/session';
import { usePage } from '../../shared/api/usePage';
import { Failure } from '../../shared/ui/Failure';
import { UploadedImage } from '../../shared/ui/UploadedImage';

type Message = { id: string; isAdmin: boolean; content: string; createdAt: string; images?: string[] };
export type Ticket = {
  id: string;
  subject: string;
  userId: string;
  status: 'OPEN' | 'RESOLVED';
  messages: Message[];
  updatedAt: string;
  /** Còn mở và tin nhắn cuối là của người dùng */
  awaitingAdmin?: boolean;
  sender: { fullName: string; email: string } | null;
};
const statuses = [
  { value: 'OPEN', label: 'Đang mở' },
  { value: 'RESOLVED', label: 'Đã giải quyết' },
  { value: '', label: 'Tất cả' },
];
export const REPLY_MAX = 4000;
const time = (iso: string) => new Date(iso).toLocaleString('vi-VN');

/** Nhãn của một yêu cầu trong danh sách */
export function ticketTag(t: Ticket) {
  if (t.status === 'RESOLVED') return <Tag>Đã giải quyết</Tag>;
  return t.awaitingAdmin ? <Tag color="gold">Chờ trả lời</Tag> : <Tag color="blue">Đã trả lời</Tag>;
}

/** Đường dẫn danh sách theo trạng thái và từ khoá */
export function ticketsPath(status: string, q: string) {
  const params = new URLSearchParams();
  if (status) params.set('status', status);
  if (q.trim()) params.set('q', q.trim());
  const query = params.toString();
  return '/admin/tickets' + (query ? '?' + query : '');
}

type Action = { kind: 'reply'; resolve: boolean } | { kind: 'status' };

/** Hội thoại và ô trả lời của yêu cầu đang chọn */
function Thread({ session, ticket, changed }: { session: Session; ticket: Ticket; changed: () => void }) {
  const [text, setText] = useState('');
  const [busy, setBusy] = useState<string>();
  const [error, setError] = useState<{ text: string; stale: boolean }>();
  const open = ticket.status === 'OPEN';
  async function run(action: Action, key: string) {
    if (busy) return;
    setBusy(key);
    setError(undefined);
    const path = '/admin/tickets/' + encodeURIComponent(ticket.id) + '/' + action.kind;
    try {
      await session.call(
        path,
        action.kind === 'reply'
          ? { updatedAt: ticket.updatedAt, content: text.trim(), ...(action.resolve && { resolve: true }) }
          : { updatedAt: ticket.updatedAt, status: open ? 'RESOLVED' : 'OPEN' },
      );
      setText('');
      message.success(
        action.kind === 'status'
          ? open
            ? 'Đã đánh dấu đã giải quyết.'
            : 'Đã mở lại yêu cầu.'
          : action.resolve
            ? 'Đã gửi trả lời và đánh dấu đã giải quyết.'
            : 'Đã gửi trả lời.',
      );
      changed();
    } catch (err) {
      // Người dùng vừa nhắn thêm hoặc admin khác vừa xử lý: tải lại để thấy bản mới, giữ nguyên chữ đang soạn
      const stale = err instanceof ApiError && err.status === 409;
      setError({ text: errorText(err), stale });
      if (stale) changed();
    } finally {
      setBusy(undefined);
    }
  }
  const empty = !text.trim();
  return (
    <section className="ticket-thread" aria-label="Hội thoại hỗ trợ">
      <header className="ticket-thread-head">
        <div>
          <h2>{ticket.subject}</h2>
          <p className="muted">
            {ticket.sender ? <MemberLink person={ticket.sender} /> : ticket.userId} · gửi {time(ticket.messages[0]?.createdAt ?? ticket.updatedAt)}
          </p>
        </div>
        {ticketTag(ticket)}
      </header>
      <ol className="ticket-messages">
        {ticket.messages.map((m) => (
          <li key={m.id} className={m.isAdmin ? 'from-admin' : 'from-user'}>
            <small>
              {m.isAdmin ? 'Quản trị viên' : 'Người dùng'} · {time(m.createdAt)}
            </small>
            <div className="bubble">{m.content}</div>
            {!!m.images?.length && (
              <Image.PreviewGroup>
                <div className="ticket-images">
                  {m.images.map((path, i) => (
                    <UploadedImage key={path} session={session} path={path} alt={`Ảnh đính kèm ${i + 1}`} width={96} />
                  ))}
                </div>
              </Image.PreviewGroup>
            )}
          </li>
        ))}
      </ol>
      {error && (
        <Alert
          className="notice"
          type="error"
          title={error.text}
          description={error.stale ? 'Đã tải lại yêu cầu. Xem tin mới rồi gửi lại.' : undefined}
        />
      )}
      {open ? (
        <div className="ticket-reply">
          <Input.TextArea
            aria-label="Nội dung trả lời"
            placeholder="Nhập câu trả lời cho người dùng"
            rows={4}
            maxLength={REPLY_MAX}
            showCount
            value={text}
            onChange={(e) => setText(e.target.value)}
            // Enter gửi như ô chat, Shift + Enter xuống dòng; đang gõ dấu (IME) thì không gửi
            onKeyDown={(e) => {
              if (e.key !== 'Enter' || e.shiftKey || e.nativeEvent.isComposing) return;
              e.preventDefault();
              if (!empty) run({ kind: 'reply', resolve: false }, 'reply');
            }}
          />
          <Space wrap className="ticket-actions">
            <Button loading={busy === 'status'} disabled={!!busy} onClick={() => run({ kind: 'status' }, 'status')}>
              Đánh dấu đã giải quyết
            </Button>
            <span className="spacer" />
            <Button
              loading={busy === 'reply'}
              disabled={empty || !!busy}
              onClick={() => run({ kind: 'reply', resolve: false }, 'reply')}
            >
              Gửi trả lời
            </Button>
            <Button
              type="primary"
              loading={busy === 'resolve'}
              disabled={empty || !!busy}
              onClick={() => run({ kind: 'reply', resolve: true }, 'resolve')}
            >
              Gửi và đánh dấu đã giải quyết
            </Button>
          </Space>
        </div>
      ) : (
        <div className="ticket-reply closed">
          <span className="muted">Yêu cầu đã giải quyết. Mở lại để trả lời tiếp.</span>
          <Button loading={busy === 'status'} onClick={() => run({ kind: 'status' }, 'status')}>
            Mở lại yêu cầu
          </Button>
        </div>
      )}
    </section>
  );
}

/** Hỗ trợ dạng hộp thư: danh sách yêu cầu bên trái, hội thoại bên phải */
export function Tickets({ session }: { session: Session }) {
  const { filter } = useWorkspace();
  // Mặc định chỉ xem yêu cầu đang mở; link từ Tổng quan cũng mở bộ lọc này
  const [status, setStatus] = useState(pickFilter(filter || 'OPEN', statuses.map((s) => s.value), 'OPEN'));
  const [q, setQ] = useState('');
  const path = ticketsPath(status, q);
  const list = usePage<Ticket>(session, path);
  const [selectedId, select] = useState<string>();
  // Tải lại cùng bộ lọc (sau khi trả lời, hoặc dữ liệu cũ 409) thì giữ danh sách đang xem:
  // hội thoại không bị gỡ nên chữ admin đang soạn và thông báo lỗi còn nguyên
  const last = useRef<{ path: string; items: Ticket[] }>({ path, items: [] });
  if (list.data) last.current = { path, items: list.data.items };
  const items = list.data?.items ?? (last.current.path === path ? last.current.items : []);
  const selected = items.find((t) => t.id === selectedId) ?? items[0];
  return (
    <div className="inbox">
      <aside className="inbox-list" aria-label="Danh sách yêu cầu">
        <Segmented block value={status} onChange={setStatus} options={statuses} />
        <Input.Search
          allowClear
          aria-label="Tìm yêu cầu"
          placeholder="Tìm theo tiêu đề, tên hoặc email"
          onSearch={(value) => setQ(value)}
        />
        {list.error ? (
          <Failure error={list.error} reload={list.reload} />
        ) : !list.data && !items.length ? (
          <Skeleton active />
        ) : !items.length ? (
          <Empty description={q ? 'Không có yêu cầu khớp từ khoá.' : 'Không có yêu cầu nào.'} />
        ) : (
          <ul>
            {items.map((t) => (
              <li key={t.id}>
                <button
                  type="button"
                  className={'inbox-item' + (t.id === selected?.id ? ' active' : '')}
                  aria-current={t.id === selected?.id}
                  onClick={() => select(t.id)}
                >
                  <span className="inbox-item-top">
                    <b>{t.subject}</b>
                    {ticketTag(t)}
                  </span>
                  <small>{t.sender ? `${t.sender.fullName} · ${t.sender.email}` : t.userId}</small>
                  <small className="muted">{time(t.updatedAt)}</small>
                </button>
              </li>
            ))}
          </ul>
        )}
        {(list.data?.total ?? 0) > 25 && <Pagination size="small" simple {...list.pagination} />}
      </aside>
      {selected ? (
        <Thread key={selected.id} session={session} ticket={selected} changed={list.reload} />
      ) : (
        <section className="ticket-thread empty">
          <Empty description="Chọn một yêu cầu để xem hội thoại." />
        </section>
      )}
    </div>
  );
}
