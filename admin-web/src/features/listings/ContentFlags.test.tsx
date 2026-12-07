// @vitest-environment jsdom
import '../../test/dom';
import { cleanup, render, screen } from '@testing-library/react';
import { afterEach, describe, expect, it } from 'vitest';
import { FlagNotice, FlagTags } from './ContentFlags';

const review = (verdict: 'OK' | 'SUSPECT' | 'MISMATCH', reason = '') => ({
  verdict,
  reason,
  checkedAt: '2026-12-08T00:00:00Z',
});

afterEach(cleanup);

describe('AI review flags', () => {
  it('shows a mismatch tag and the AI reason', () => {
    const reason = 'Ảnh là máy giặt, tiêu đề ghi tủ lạnh';
    render(
      <>
        <FlagTags flags={[]} ai={review('MISMATCH', reason)} />
        <FlagNotice ai={review('MISMATCH', reason)} />
      </>,
    );
    expect(screen.getByText('Ảnh không khớp')).toBeTruthy();
    expect(
      screen.getByText(
        new RegExp(`không khớp tiêu đề hoặc danh mục: ${reason}`),
      ),
    ).toBeTruthy();
  });

  it('keeps the prohibited tag and shows nothing for OK', () => {
    const { container } = render(<FlagTags flags={[]} ai={review('OK')} />);
    expect(container.textContent).toBe('');
    render(<FlagTags flags={[]} ai={review('SUSPECT', 'Súng')} />);
    expect(screen.getByText('AI nghi hàng cấm')).toBeTruthy();
  });
});
