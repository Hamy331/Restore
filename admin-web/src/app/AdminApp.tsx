import { Suspense, useEffect, useState } from 'react';
import { Alert, Badge, Button, Card, Drawer, Form, Grid, Input, Menu, Spin, Typography } from 'antd';
import type { MenuProps } from 'antd';
import { Session, errorText } from '../shared/api/session';
import { CalendarOutlined, LogoutOutlined } from '@ant-design/icons';
import { MarketplaceLink } from './MarketplaceLink';
import { WorkspaceContext } from './workspace';
import { allowed, movedSections, sections } from './navigation';
import { readRoute, routeHash } from './route';

/** Mục đã gộp vào mục khác: link cũ vẫn mở đúng chỗ */
function followMoved(route: { key: string; filter: string }) {
  return movedSections[route.key] ?? route;
}

/** Số việc đang chờ theo key mục menu (/admin/badges); tải lại mỗi lần đổi mục. Lỗi thì không hiện số */
function useBadges(session: Session | undefined, section: string) {
  const [badges, setBadges] = useState<Record<string, number>>({});
  useEffect(() => {
    if (!session) return;
    let current = true;
    session
      .call<Record<string, number>>('/admin/badges')
      .then((data) => current && setBadges(data))
      .catch(() => current && setBadges({}));
    return () => {
      current = false;
    };
  }, [session, section]);
  return badges;
}

type NavigationProps = {
  items: MenuProps['items'];
  selected: string;
  onSelect: (key: string) => void;
};

function Brand() {
  return (
    <div className="identity">
      <img className="logo" src="/favicon.png" alt="" />
      <div>
        <b>RoundStore</b>
        <small>Bảng quản trị</small>
      </div>
    </div>
  );
}
function Navigation({ items, selected, onSelect }: NavigationProps) {
  return (
    <nav aria-label="Menu quản trị">
      <Menu
        mode="inline"
        selectedKeys={[selected]}
        items={items}
        onClick={({ key }) => onSelect(key)}
      />
    </nav>
  );
}

function MobileNavigation(props: NavigationProps) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <Button aria-label="Mở menu quản trị" aria-expanded={open} onClick={() => setOpen(true)}>
        <span aria-hidden="true">☰</span>
      </Button>
      <Drawer
        title="Menu quản trị"
        placement="left"
        size={252}
        open={open}
        onClose={() => setOpen(false)}
        styles={{ body: { padding: '12px 8px' } }}
      >
        <Navigation
          {...props}
          onSelect={(key) => {
            props.onSelect(key);
            setOpen(false);
          }}
        />
        <MarketplaceLink />
      </Drawer>
    </>
  );
}

export function AdminApp() {
  const { lg: desktop } = Grid.useBreakpoint();
  const [auth, setAuth] = useState<Awaited<ReturnType<typeof Session.login>>>();
  const [{ key, filter }, setRoute] = useState(() => followMoved(readRoute()));
  useEffect(() => {
    const follow = () => {
      setRoute(followMoved(readRoute()));
      window.scrollTo(0, 0);
    };
    window.addEventListener('hashchange', follow);
    return () => window.removeEventListener('hashchange', follow);
  }, []);
  const [busy, setBusy] = useState(false),
    // Cookie phiên là httpOnly nên JS không biết trước có phiên hay không: luôn thử mở lại
    [restoring, setRestoring] = useState(true),
    [error, setError] = useState('');
  function expired() {
    setAuth(undefined);
    setError('Phiên đăng nhập đã hết hạn.');
  }
  useEffect(() => {
    if (!restoring) return;
    Session.restore(expired)
      .then(setAuth)
      .catch((err) => setError(errorText(err)))
      .finally(() => setRestoring(false));
  }, []); // Chỉ chạy một lần khi mở trang
  const badges = useBadges(auth?.session, key + '/' + filter);
  async function login({ email, password }: { email: string; password: string }) {
    if (busy) return;
    setBusy(true);
    setError('');
    try {
      setAuth(await Session.login(email.trim(), password, expired));
    } catch (err) {
      setError(errorText(err));
    } finally {
      setBusy(false);
    }
  }
  async function logout() {
    if (!auth || busy) return;
    setBusy(true);
    try {
      await auth.session.logout();
    } catch {
      setError('Đã đóng phiên trên tab này. Máy chủ chưa xác nhận đăng xuất.');
    } finally {
      setAuth(undefined);
      setBusy(false);
    }
  }
  if (restoring)
    return (
      <main className="login">
        <Spin size="large" aria-label="Đang mở lại phiên đăng nhập" />
      </main>
    );
  if (!auth)
    return (
      <main className="login">
        <Card className="login-card">
          <div className="brand">RoundStore</div>
          <Typography.Title level={2}>Đăng nhập quản trị</Typography.Title>
          <Form layout="vertical" onFinish={login}>
            <Form.Item
              name="email"
              label="Email"
              rules={[{ required: true, type: 'email', message: 'Nhập địa chỉ email hợp lệ.' }]}
            >
              <Input autoComplete="username" />
            </Form.Item>
            <Form.Item
              name="password"
              label="Mật khẩu"
              rules={[{ required: true, message: 'Nhập mật khẩu.' }]}
            >
              <Input.Password autoComplete="current-password" />
            </Form.Item>
            {error && <Alert type="error" title={error} className="notice" />}
            <Button type="primary" block htmlType="submit" loading={busy}>
              Đăng nhập
            </Button>
          </Form>
        </Card>
      </main>
    );
  const permissions = auth.admin.permissions;
  const visible = sections.filter((item) => allowed(item.permission, permissions));
  const active = visible.find((item) => item.key === key) ?? visible[0];
  const View = active.View;
  function openSection(next: string, nextFilter = '') {
    if (!visible.some((item) => item.key === next)) return;
    window.location.hash = routeHash(next, nextFilter);
  }
  const groups = [...new Set(visible.map((item) => item.group))];
  const items: MenuProps['items'] = groups.flatMap((group): NonNullable<MenuProps['items']> => {
    const children = visible
      .filter((item) => item.group === group)
      .map(({ key, label, icon: Icon }) => ({
        key,
        icon: <Icon />,
        // Số 0 thì Badge tự ẩn
        label: (
          <span className="menu-label">
            {label}
            <Badge count={badges[key] ?? 0} overflowCount={99} size="small" />
          </span>
        ),
      }));
    return group ? [{ type: 'group' as const, key: group, label: group, children }] : children;
  });
  const navigation = { items, selected: active.key, onSelect: openSection };
  const date = new Date().toLocaleDateString('vi-VN', {
    weekday: 'long',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  });
  const name = auth.admin.fullName;
  return (
    <WorkspaceContext.Provider
      value={{
        openSection,
        canOpen: (id) => visible.some((s) => s.key === id),
        can: (permission) => permissions.includes(permission),
        filter,
      }}
    >
      <div className="workspace">
        {desktop && (
          <aside className="admin-sidebar">
            <Brand />
            <Navigation {...navigation} />
            <MarketplaceLink />
          </aside>
        )}
        <div className="workspace-body">
          <header className="admin-header">
            {!desktop && <MobileNavigation {...navigation} />}
            <div className="crumb">
              <span>Quản trị</span>
              <i>›</i>
              <b>{active.label}</b>
            </div>
            <div className="account-area">
              <span className="date-chip">
                <CalendarOutlined /> {date}
              </span>
              <div className="account-chip">
                <span className="avatar">{name.slice(0, 2).toUpperCase()}</span>
                <div className="account-name">
                  <b>{name}</b>
                  <small>Quản trị viên</small>
                </div>
                <Button
                  type="text"
                  icon={<LogoutOutlined />}
                  aria-label="Đăng xuất"
                  loading={busy}
                  onClick={logout}
                >
                  <span className="logout-label">Đăng xuất</span>
                </Button>
              </div>
            </div>
          </header>
          <main className="content" key={active.key + '/' + filter}>
            <div className="page-heading">
              {active.key === 'dashboard' && <div className="date-kicker">{date}</div>}
              <h1>{active.label}</h1>
              <p>{active.detail}</p>
            </div>
            <div
              className={
                ['dashboard', 'reports', 'audit', 'members'].includes(active.key)
                  ? 'page-sections'
                  : 'panel module-panel'
              }
            >
              <Suspense fallback={<Spin className="view-loading" aria-label="Đang tải mục quản trị" />}>
                <View session={auth.session} />
              </Suspense>
            </div>
          </main>
        </div>
      </div>
    </WorkspaceContext.Provider>
  );
}
