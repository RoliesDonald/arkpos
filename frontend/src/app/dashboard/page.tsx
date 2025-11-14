'use client';

import React, { useState } from 'react';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import DashboardContent from '@/components/dashboard/DashboardContent';
import BranchManagementPage from '@/components/dashboard/BranchManagementPage';
import UserManagementPage from '@/components/dashboard/UserManagementPage';
import InventoryPage from '@/components/dashboard/InventoryPage';
import PlaceholderPage from '@/components/dashboard/PlaceholderPage';
import CashierPage from '@/components/dashboard/CashierPage';
import { ShoppingCart, CreditCard, FileText, BarChart, Settings, Package } from 'lucide-react';

export default function DashboardPage() {
  const [currentPage, setCurrentPage] = useState('dashboard');

  const renderCurrentPage = () => {
    switch (currentPage) {
      case 'dashboard':
        return <DashboardContent />;
      case 'branches':
        return <BranchManagementPage />;
      case 'users':
        return <UserManagementPage />;
      case 'inventory':
        return <InventoryPage />;
      case 'sales':
        // Redirect to standalone cashier page
        if (typeof window !== 'undefined') {
          window.location.href = '/cashier';
          return <div>Redirecting to Cashier...</div>;
        }
        return <CashierPage />;
      case 'transactions':
        return (
          <PlaceholderPage
            title="Transaction Management"
            description="View, search, and manage all sales transactions across your stores with detailed filters and reporting."
            icon={CreditCard}
          />
        );
      case 'sales-reports':
        return (
          <PlaceholderPage
            title="Sales Reports"
            description="Analyze sales performance, trends, and revenue metrics across all branches and time periods."
            icon={BarChart}
          />
        );
      case 'inventory-reports':
        return (
          <PlaceholderPage
            title="Inventory Reports"
            description="Track stock movements, inventory turnover, and generate comprehensive warehouse reports."
            icon={Package}
          />
        );
      case 'financial-reports':
        return (
          <PlaceholderPage
            title="Financial Reports"
            description="Generate profit & loss statements, tax reports, and financial analytics for accounting purposes."
            icon={FileText}
          />
        );
      case 'settings':
        return (
          <PlaceholderPage
            title="System Settings"
            description="Configure system preferences, manage integrations, and customize your ARKPOS platform."
            icon={Settings}
          />
        );
      default:
        return <DashboardContent />;
    }
  };

  return (
    <DashboardLayout
      currentPage={currentPage}
      onPageChange={setCurrentPage}
    >
      {renderCurrentPage()}
    </DashboardLayout>
  );
}