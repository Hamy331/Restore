import { createRoot } from 'react-dom/client';
import { ConfigProvider } from 'antd';
import viVN from 'antd/locale/vi_VN';
import { AdminApp } from './app/AdminApp';
import './style.css';
// Màu RoundStore, khớp frontend/lib/core/constants/app_colors.dart (actionPrimary, actionSoft)
createRoot(document.getElementById('root')!).render(
  <ConfigProvider
    locale={viVN}
    theme={{
      token: {
        colorPrimary: '#1068FE',
        colorText: '#1F2329',
        colorTextSecondary: '#646A73',
        colorBorder: '#D9DCE1',
        colorBorderSecondary: '#E5E7EB',
        colorBgLayout: '#F4F5F7',
        borderRadius: 8,
        fontFamily: 'Roboto, Segoe UI, Arial, sans-serif',
      },
      components: {
        Menu: { itemSelectedBg: '#EDF4FF', itemSelectedColor: '#0956D6' },
        Table: { headerBg: '#F7F8FA' },
      },
    }}
  >
    <AdminApp />
  </ConfigProvider>,
);
