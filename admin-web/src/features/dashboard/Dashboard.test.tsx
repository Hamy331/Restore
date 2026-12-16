// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen } from '@testing-library/react';
import { WorkspaceContext } from '../../app/workspace';
import type { Session } from '../../shared/api/session';
import { Dashboard } from './Dashboard';

afterEach(cleanup);

const overview = {
  pendingListings: 0, pendingEdits: 0, openReports: 0, pendingStores: 0, pendingPartners: 0,
  activeUsers: 5, activeListings: 9, autoRefused: 4, logs: [],
};
const insights = { daily: [], packages: [], categories: 3, openTickets: 1, asOf: '2026-12-17T00:00:00Z' };

it('hiện số tin hệ thống tự từ chối, bấm vào mở nhật ký lọc theo "Hệ thống"', async () => {
  const call = vi.fn((path: string) => Promise.resolve(path.endsWith('/insights') ? insights : overview));
  const openSection = vi.fn();
  render(
    <WorkspaceContext.Provider value={{ canOpen: () => true, can: () => true, openSection, filter: '' }}>
      <Dashboard session={{ call } as unknown as Session} />
    </WorkspaceContext.Provider>,
  );
  const tile = (await screen.findByText('Hệ thống tự từ chối (30 ngày)')).closest('button')!;
  expect(tile.textContent).toContain('4');
  fireEvent.click(tile);
  expect(openSection).toHaveBeenCalledWith('audit', 'LISTING|Hệ thống');
});
