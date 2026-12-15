import { useState } from 'react';
import { Alert, Button, Descriptions, Segmented, Skeleton, Table, Tag, Tooltip } from 'antd';
import { ReloadOutlined, RobotOutlined } from '@ant-design/icons';
import { Session } from '../../shared/api/session';
import { useResource } from '../../shared/api/useResource';
import { Failure } from '../../shared/ui/Failure';
import { Panel } from '../../shared/ui/Panel';
import { vnd } from '../commerce/PackageFields';
import { MemberLink } from '../members/MemberLink';
import { ReviewOverrides } from './ReviewOverrides';
import {
  callStatus, compact, count, featureLabel, features, percentText, ranges,
  type AiRange, type AiSummary,
} from './aiTypes';

const HOUR = 3_600_000;
const DAY = 24 * HOUR;
const SPAN: Record<AiRange, number> = { '1d': 1, '7d': 7, '30d': 30 };

/** Khoá ô trên biểu đồ theo giờ Việt Nam, giống máy chủ: "2026-12-03" hoặc "2026-12-03T14" */
const vnKey = (ms: number, hour: boolean) => new Date(ms + 7 * HOUR).toISOString().slice(0, hour ? 13 : 10);

/** Các ô của biểu đồ, kết thúc ở giờ / ngày hiện tại (tính từ since của máy chủ) */
export function bucketKeys(summary: Pick<AiSummary, 'range' | 'since' | 'bucket'>) {
  const hour = summary.bucket === 'hour';
  const end = new Date(summary.since).getTime() + SPAN[summary.range] * DAY;
  const n = hour ? 24 : SPAN[summary.range];
  return Array.from({ length: n }, (_, i) => vnKey(end - (n - 1 - i) * (hour ? HOUR : DAY), hour));
}
const keyLabel = (key: string) =>
  key.length > 10 ? key.slice(11) + 'h' : key.slice(8, 10) + '/' + key.slice(5, 7);

type Metric = 'calls' | 'costVnd';

/** Biểu đồ cột chồng theo tính năng (lượt gọi hoặc chi phí) */
function UsageChart({ summary }: { summary: AiSummary }) {
  const [metric, setMetric] = useState<Metric>('calls');
  const keys = bucketKeys(summary);
  const cells = new Map(keys.map((key) => [key, new Map<string, number>()]));
  for (const row of summary.series) {
    const cell = cells.get(row.at);
    if (cell) cell.set(row.feature, (cell.get(row.feature) ?? 0) + row[metric]);
  }
  const totals = new Map([...cells].map(([key, cell]) => [key, [...cell.values()].reduce((a, b) => a + b, 0)]));
  const max = Math.max(1, ...totals.values());
  const used = [...new Set(summary.series.map((row) => row.feature))];
  const format = (value: number) => (metric === 'calls' ? count(value) + ' lượt' : vnd(value));
  return (
    <Panel
      title="Lượt gọi theo thời gian"
      detail={summary.bucket === 'hour' ? 'Theo giờ, giờ Việt Nam' : 'Theo ngày, giờ Việt Nam'}
      action={
        <Segmented<Metric>
          size="small"
          aria-label="Số liệu biểu đồ"
          options={[
            { value: 'calls', label: 'Lượt gọi' },
            { value: 'costVnd', label: 'Chi phí' },
          ]}
          value={metric}
          onChange={setMetric}
        />
      }
    >
      <div className="chart-wrap">
        <div className="chart" aria-label="Biểu đồ lượt gọi AI">
          {[...cells].map(([key, cell]) => {
            const total = totals.get(key) ?? 0;
            const title = [keyLabel(key) + ' · ' + format(total),
              ...[...cell].filter(([, v]) => v).map(([f, v]) => featureLabel(f) + ': ' + format(v))].join('\n');
            return (
              <Tooltip key={key} title={<span style={{ whiteSpace: 'pre-line' }}>{title}</span>}>
                <div className="bar-slot" aria-label={keyLabel(key) + ' · ' + format(total)}>
                  <div className="stack" style={{ height: (total / max) * 96 + '%', minHeight: total ? 3 : 0 }}>
                    {[...cell].map(([feature, value]) => (
                      <span
                        key={feature}
                        style={{ flexGrow: value, background: features[feature]?.color ?? '#8a8b93' }}
                      />
                    ))}
                  </div>
                </div>
              </Tooltip>
            );
          })}
          {!summary.totals.calls && (
            <span className="chart-empty">
              <RobotOutlined /> Chưa có lượt gọi AI trong kỳ
            </span>
          )}
        </div>
        <div className="chart-axis">
          <span>{keyLabel(keys[0])}</span>
          <span>{keyLabel(keys[Math.floor(keys.length / 2)])}</span>
          <span>{keyLabel(keys[keys.length - 1])}</span>
        </div>
        {!!used.length && (
          <div className="chart-legend">
            {used.map((feature) => (
              <span key={feature}>
                <i style={{ background: features[feature]?.color ?? '#8a8b93' }} />
                {featureLabel(feature)}
              </span>
            ))}
          </div>
        )}
      </div>
    </Panel>
  );
}

/** Chi phí và hiệu quả AI: thẻ tổng, biểu đồ, bảng theo tính năng, hiệu quả soạn / duyệt tin, người dùng nhiều nhất */
export function AiUsage({ session, onOpenSettings }: { session: Session; onOpenSettings: () => void }) {
  const [range, setRange] = useState<AiRange>('7d');
  const [overrides, setOverrides] = useState(false);
  const { data, error, reload } = useResource<AiSummary>(session, '/admin/ai/summary?range=' + range);
  const tools = (
    <div className="ai-tools">
      <Segmented<AiRange> aria-label="Khoảng thời gian" options={ranges} value={range} onChange={setRange} />
      <Button icon={<ReloadOutlined />} onClick={reload}>
        Làm mới
      </Button>
    </div>
  );
  if (error)
    return (
      <div className="ai-page">
        {tools}
        <Failure error={error} reload={reload} />
      </div>
    );
  if (!data)
    return (
      <div className="ai-page">
        {tools}
        <Skeleton active />
      </div>
    );
  const { totals, compose, review, assisted } = data;
  const rangeLabel = ranges.find((r) => r.value === range)?.label;
  const cards = [
    { label: 'Lượt gọi AI', value: count(totals.calls), note: rangeLabel + ' qua' },
    { label: 'Token đã dùng', value: compact(totals.tokens), note: 'Đầu vào, trả lời và suy nghĩ' },
    { label: 'Chi phí ước tính', value: vnd(totals.costVnd), note: 'Tỉ giá ' + count(data.usdToVnd) + 'đ / USD' },
    {
      label: 'Tỉ lệ lỗi',
      value: percentText(totals.errorRate),
      note: totals.errors ? count(totals.errors) + ' lượt không thành công' : 'Không có lượt lỗi',
      warm: (totals.errorRate ?? 0) >= 5,
    },
  ];
  return (
    <div className="ai-page">
      {tools}
      {!!data.unpricedModels.length && (
        <Alert
          type="warning"
          title={`Model chưa có giá nên chi phí đang tính 0đ: ${data.unpricedModels.join(', ')}`}
          action={<Button onClick={onOpenSettings}>Điền bảng giá</Button>}
        />
      )}
      <Panel title="Tổng quan" detail="Mọi lượt gọi Gemini của app, kể cả lượt bị chặn và lỗi">
        <div className="ai-cards">
          {cards.map((card) => (
            <div key={card.label} className="queue-item">
              <span>{card.label}</span>
              <strong>{card.value}</strong>
              <small className={card.warm ? 'warm' : undefined}>{card.note}</small>
            </div>
          ))}
        </div>
        {!!totals.errorsByStatus.length && (
          <div className="ai-errors">
            {totals.errorsByStatus.map((row) => (
              <Tag key={row.status}>
                {callStatus[row.status] ?? row.status}: {count(row.count)}
              </Tag>
            ))}
          </div>
        )}
      </Panel>
      <UsageChart summary={data} />
      <Panel title="Theo tính năng" detail="Thời gian chờ tính trên lượt thật sự gọi Gemini">
        <Table
          rowKey="feature"
          pagination={false}
          dataSource={data.features}
          scroll={{ x: 640 }}
          locale={{ emptyText: 'Chưa có lượt gọi' }}
          columns={[
            {
              title: 'Tính năng',
              render: (_, r) => (
                <span className="legend-cell">
                  <i style={{ background: features[r.feature]?.color ?? '#8a8b93' }} />
                  {featureLabel(r.feature)}
                </span>
              ),
            },
            { title: 'Lượt gọi', align: 'right', render: (_, r) => count(r.calls) },
            { title: 'Token', align: 'right', render: (_, r) => compact(r.tokens) },
            { title: 'Chi phí', align: 'right', render: (_, r) => vnd(r.costVnd) },
            {
              title: 'Lỗi',
              align: 'right',
              render: (_, r) => (r.errors ? <span className="warm">{count(r.errors)}</span> : 0),
            },
            { title: 'Chờ TB', align: 'right', render: (_, r) => (Math.round(r.latencyMs / 100) / 10).toLocaleString('vi-VN') + ' giây' },
          ]}
        />
      </Panel>
      <div className="ai-split">
        <Panel title="AI soạn tin" detail="Người bán chụp ảnh, AI gợi ý tiêu đề, mô tả, thông tin">
          <Descriptions size="small" column={1} className="ai-facts">
            <Descriptions.Item label="Lượt soạn thành công">{count(compose.suggestions)}</Descriptions.Item>
            <Descriptions.Item label="Người bán bấm dùng gợi ý">
              {percentText(compose.appliedRate)} ({count(compose.applied)}/{count(compose.matched)})
            </Descriptions.Item>
            <Descriptions.Item label="Ảnh không hợp danh mục">{percentText(compose.mismatchRate)}</Descriptions.Item>
            <Descriptions.Item label="Nghi hàng cấm, không gợi ý">{percentText(compose.prohibitedRate)}</Descriptions.Item>
            <Descriptions.Item label="Số trường AI điền được (TB)">
              {compose.avgFilledFields.toLocaleString('vi-VN')}
            </Descriptions.Item>
          </Descriptions>
        </Panel>
        <Panel title="AI duyệt tin" detail="AI xem ảnh và nội dung tin chờ duyệt">
          <Descriptions size="small" column={1} className="ai-facts">
            <Descriptions.Item label="Thấy bình thường">{count(review.verdicts.OK)}</Descriptions.Item>
            <Descriptions.Item label="Nghi hàng cấm">{count(review.verdicts.SUSPECT)}</Descriptions.Item>
            <Descriptions.Item label="Ảnh không khớp tiêu đề / danh mục">{count(review.verdicts.MISMATCH ?? 0)}</Descriptions.Item>
            <Descriptions.Item label="Không kết luận">{count(review.verdicts.UNKNOWN)}</Descriptions.Item>
            <Descriptions.Item label="Hệ thống tự duyệt">{count(review.autoApproved)}</Descriptions.Item>
            <Descriptions.Item label="Hệ thống tự từ chối / yêu cầu sửa">{count(review.autoRefused)}</Descriptions.Item>
            <Descriptions.Item label="Admin quyết định ngược AI">
              {percentText(review.overrideRate)} ({count(review.overrides)}/{count(review.checked)})
            </Descriptions.Item>
          </Descriptions>
          <div className="ai-panel-foot">
            <Button disabled={!review.overrides} onClick={() => setOverrides(true)}>
              Xem {count(review.overrides)} tin admin đảo kết quả AI
            </Button>
          </div>
        </Panel>
        <Panel title="Tin dùng AI soạn" detail="So tỉ lệ được duyệt ngay lần đầu">
          <Descriptions size="small" column={1} className="ai-facts">
            <Descriptions.Item label="Tin mới có dùng AI soạn">
              {count(assisted.listings)}/{count(assisted.totalListings)}
            </Descriptions.Item>
            <Descriptions.Item label="Được duyệt (có AI)">
              {percentText(assisted.withAi.approvalRate)} ({count(assisted.withAi.approved)}/{count(assisted.withAi.decided)})
            </Descriptions.Item>
            <Descriptions.Item label="Được duyệt (không AI)">
              {percentText(assisted.withoutAi.approvalRate)} ({count(assisted.withoutAi.approved)}/
              {count(assisted.withoutAi.decided)})
            </Descriptions.Item>
          </Descriptions>
        </Panel>
      </div>
      <Panel title="Người dùng nhiều nhất" detail="10 tài khoản tốn chi phí AI nhất trong kỳ">
        <Table
          rowKey="id"
          pagination={false}
          dataSource={data.topUsers}
          scroll={{ x: 640 }}
          locale={{ emptyText: 'Chưa có người dùng gọi AI' }}
          columns={[
            { title: 'Thành viên', render: (_, r) => <MemberLink person={r} /> },
            { title: 'Lượt gọi', align: 'right', render: (_, r) => count(r.calls) },
            { title: 'Token', align: 'right', render: (_, r) => compact(r.tokens) },
            { title: 'Chi phí', align: 'right', render: (_, r) => vnd(r.costVnd) },
            {
              title: 'Bị chặn vì gọi nhiều',
              align: 'right',
              render: (_, r) => (r.limited ? <span className="warm">{count(r.limited)}</span> : 0),
            },
          ]}
        />
      </Panel>
      {overrides && <ReviewOverrides session={session} range={range} onClose={() => setOverrides(false)} />}
    </div>
  );
}
