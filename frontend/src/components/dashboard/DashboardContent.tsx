'use client';

import React from 'react';
import {
  TrendingUp,
  TrendingDown,
  Package,
  ShoppingCart,
  AlertTriangle,
  DollarSign,
  Store,
  Users2,
  CreditCard,
  BarChart3,
  Eye
} from 'lucide-react';

// Mock data for demonstration
const mockDashboardData = {
  overview: {
    totalSales: 284750,
    salesGrowth: 12.5,
    totalOrders: 1423,
    ordersGrowth: 8.2,
    totalCustomers: 8932,
    customersGrowth: 15.3,
    averageOrderValue: 200.12,
    aovGrowth: -2.1
  },
  branches: [
    {
      id: 1,
      name: 'Main Store - Jakarta',
      location: 'Jakarta Pusat',
      todaySales: 45230,
      salesTarget: 50000,
      performance: 90.5,
      status: 'active',
      staffCount: 12,
      todayOrders: 234
    },
    {
      id: 2,
      name: 'Branch Store - Surabaya',
      location: 'Surabaya Selatan',
      todaySales: 38120,
      salesTarget: 40000,
      performance: 95.3,
      status: 'active',
      staffCount: 8,
      todayOrders: 189
    },
    {
      id: 3,
      name: 'Branch Store - Bandung',
      location: 'Bandung Utara',
      todaySales: 29850,
      salesTarget: 35000,
      performance: 85.3,
      status: 'active',
      staffCount: 6,
      todayOrders: 156
    },
    {
      id: 4,
      name: 'Branch Store - Medan',
      location: 'Medan Kota',
      todaySales: 5120,
      salesTarget: 15000,
      performance: 34.1,
      status: 'maintenance',
      staffCount: 4,
      todayOrders: 28
    }
  ],
  topProducts: [
    { name: 'Indomie Goreng', category: 'Food', sold: 245, revenue: 1225000, trend: 12.5 },
    { name: 'Coca-Cola 500ml', category: 'Beverages', sold: 189, revenue: 945000, trend: -5.2 },
    { name: 'Rinso Detergent', category: 'Household', sold: 167, revenue: 1670000, trend: 8.7 },
    { name: 'Kinder Joy', category: 'Snacks', sold: 156, revenue: 1248000, trend: 23.1 },
    { name: 'Pocari Sweat 350ml', category: 'Beverages', sold: 142, revenue: 852000, trend: 15.3 }
  ],
  stockAlerts: [
    { productName: 'Sarden ABC', sku: 'SN001', currentStock: 8, minStock: 20, branch: 'Main Store' },
    { productName: 'Baterai AA', sku: 'BT002', currentStock: 15, minStock: 30, branch: 'Surabaya' },
    { productName: 'Masker Medis', sku: 'MK003', currentStock: 12, minStock: 50, branch: 'Bandung' },
    { productName: 'Tissue Paseo', sku: 'TS004', currentStock: 25, minStock: 40, branch: 'Main Store' }
  ],
  recentTransactions: [
    { id: 'TRX001', time: '10:45', cashier: 'Ahmad', amount: 156750, branch: 'Main Store', items: 12 },
    { id: 'TRX002', time: '10:42', cashier: 'Siti', amount: 89300, branch: 'Surabaya', items: 6 },
    { id: 'TRX003', time: '10:41', cashier: 'Budi', amount: 234500, branch: 'Main Store', items: 18 },
    { id: 'TRX004', time: '10:38', cashier: 'Diana', amount: 67200, branch: 'Bandung', items: 4 }
  ]
};

const StatCard = ({
  title,
  value,
  growth,
  icon: Icon,
  color = 'blue'
}: {
  title: string;
  value: string | number;
  growth?: number;
  icon: any;
  color?: string;
}) => (
  <div className="bg-white p-6 rounded-lg shadow hover:shadow-md transition-shadow">
    <div className="flex items-center justify-between mb-4">
      <div className={`w-12 h-12 bg-${color}-100 rounded-lg flex items-center justify-center`}>
        <Icon className={`h-6 w-6 text-${color}-600`} />
      </div>
      {growth !== undefined && (
        <div className={`flex items-center text-sm font-medium ${
          growth >= 0 ? 'text-green-600' : 'text-red-600'
        }`}>
          {growth >= 0 ? <TrendingUp className="h-4 w-4 mr-1" /> : <TrendingDown className="h-4 w-4 mr-1" />}
          {Math.abs(growth)}%
        </div>
      )}
    </div>
    <div>
      <p className="text-sm text-gray-600 mb-1">{title}</p>
      <p className="text-2xl font-bold text-gray-900">
        {typeof value === 'number' ? value.toLocaleString('id-ID') : value}
      </p>
    </div>
  </div>
);

const BranchCard = ({ branch }: { branch: any }) => {
  const statusColors = {
    active: 'bg-green-100 text-green-800',
    maintenance: 'bg-yellow-100 text-yellow-800',
    closed: 'bg-red-100 text-red-800'
  };

  return (
    <div className="bg-white p-6 rounded-lg shadow hover:shadow-md transition-shadow cursor-pointer">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center space-x-3">
          <Store className="h-8 w-8 text-blue-600" />
          <div>
            <h3 className="font-semibold text-gray-900">{branch.name}</h3>
            <p className="text-sm text-gray-500">{branch.location}</p>
          </div>
        </div>
        <span className={`px-2 py-1 text-xs font-medium rounded-full ${statusColors[branch.status]}`}>
          {branch.status}
        </span>
      </div>

      <div className="grid grid-cols-2 gap-4 mb-4">
        <div>
          <p className="text-xs text-gray-500 mb-1">Today Sales</p>
          <p className="text-lg font-bold text-gray-900">
            Rp {branch.todaySales.toLocaleString('id-ID')}
          </p>
          <div className="flex items-center mt-1">
            <div className="flex-1 bg-gray-200 rounded-full h-2">
              <div
                className={`h-2 rounded-full ${
                  branch.performance >= 90 ? 'bg-green-500' :
                  branch.performance >= 70 ? 'bg-yellow-500' : 'bg-red-500'
                }`}
                style={{ width: `${branch.performance}%` }}
              ></div>
            </div>
            <span className="text-xs text-gray-600 ml-2">{branch.performance}%</span>
          </div>
        </div>
        <div>
          <p className="text-xs text-gray-500 mb-1">Target</p>
          <p className="text-sm font-medium text-gray-700">
            Rp {branch.salesTarget.toLocaleString('id-ID')}
          </p>
          <p className="text-xs text-gray-500 mt-1">{branch.todayOrders} orders</p>
        </div>
      </div>

      <div className="flex items-center justify-between text-sm text-gray-600">
        <div className="flex items-center">
          <Users2 className="h-4 w-4 mr-1" />
          <span>{branch.staffCount} staff</span>
        </div>
        <div className="flex items-center">
          <Eye className="h-4 w-4 mr-1" />
          <span className="text-blue-600 hover:text-blue-800">View Details</span>
        </div>
      </div>
    </div>
  );
};

export default function DashboardContent() {
  return (
    <div className="p-6">
      {/* Welcome Section */}
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-gray-900 mb-2">
          Welcome back!
        </h1>
        <p className="text-gray-600 text-lg">
          Here's what's happening with your ARKPOS system today.
        </p>
      </div>

      {/* Overview Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard
          title="Total Sales"
          value={`Rp ${mockDashboardData.overview.totalSales.toLocaleString('id-ID')}`}
          growth={mockDashboardData.overview.salesGrowth}
          icon={DollarSign}
          color="green"
        />
        <StatCard
          title="Total Orders"
          value={mockDashboardData.overview.totalOrders}
          growth={mockDashboardData.overview.ordersGrowth}
          icon={ShoppingCart}
          color="blue"
        />
        <StatCard
          title="Total Customers"
          value={mockDashboardData.overview.totalCustomers.toLocaleString('id-ID')}
          growth={mockDashboardData.overview.customersGrowth}
          icon={Users2}
          color="purple"
        />
        <StatCard
          title="Avg Order Value"
          value={`Rp ${mockDashboardData.overview.averageOrderValue.toLocaleString('id-ID')}`}
          growth={mockDashboardData.overview.aovGrowth}
          icon={CreditCard}
          color="orange"
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        {/* Branch Performance */}
        <div className="lg:col-span-2">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-lg font-semibold text-gray-900">Branch Performance</h3>
            <button className="text-sm text-blue-600 hover:text-blue-800">View All</button>
          </div>
          <div className="grid grid-cols-1 gap-4">
            {mockDashboardData.branches.map((branch) => (
              <BranchCard key={branch.id} branch={branch} />
            ))}
          </div>
        </div>

        {/* Side Column */}
        <div className="space-y-6">
          {/* Stock Alerts */}
          <div className="bg-white p-6 rounded-lg shadow">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-lg font-semibold text-gray-900">Stock Alerts</h3>
              <AlertTriangle className="h-5 w-5 text-yellow-600" />
            </div>
            <div className="space-y-3">
              {mockDashboardData.stockAlerts.slice(0, 3).map((alert, index) => (
                <div key={index} className="flex items-center justify-between p-3 bg-yellow-50 rounded-lg">
                  <div>
                    <p className="font-medium text-gray-900">{alert.productName}</p>
                    <p className="text-sm text-gray-600">{alert.branch}</p>
                  </div>
                  <div className="text-right">
                    <p className="text-sm font-medium text-red-600">{alert.currentStock} left</p>
                    <p className="text-xs text-gray-500">Min: {alert.minStock}</p>
                  </div>
                </div>
              ))}
              <button className="w-full text-center text-sm text-blue-600 hover:text-blue-800 py-2">
                View All Alerts
              </button>
            </div>
          </div>

          {/* Top Products */}
          <div className="bg-white p-6 rounded-lg shadow">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-lg font-semibold text-gray-900">Popular Products</h3>
              <BarChart3 className="h-5 w-5 text-green-600" />
            </div>
            <div className="space-y-3">
              {mockDashboardData.topProducts.slice(0, 4).map((product, index) => (
                <div key={index} className="flex items-center justify-between">
                  <div className="flex-1">
                    <p className="font-medium text-gray-900">{product.name}</p>
                    <p className="text-xs text-gray-500">{product.category}</p>
                  </div>
                  <div className="text-right">
                    <p className="text-sm font-medium text-gray-900">{product.sold} sold</p>
                    <p className={`text-xs ${
                      product.trend >= 0 ? 'text-green-600' : 'text-red-600'
                    }`}>
                      {product.trend >= 0 ? '+' : ''}{product.trend}%
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Recent Activity */}
          <div className="bg-white p-6 rounded-lg shadow">
            <h3 className="text-lg font-semibold text-gray-900 mb-4">Recent Transactions</h3>
            <div className="space-y-3">
              {mockDashboardData.recentTransactions.slice(0, 3).map((transaction) => (
                <div key={transaction.id} className="flex items-center justify-between text-sm">
                  <div>
                    <p className="font-medium text-gray-900">{transaction.id}</p>
                    <p className="text-xs text-gray-500">{transaction.cashier} • {transaction.time}</p>
                  </div>
                  <div className="text-right">
                    <p className="font-medium text-gray-900">
                      Rp {transaction.amount.toLocaleString('id-ID')}
                    </p>
                    <p className="text-xs text-gray-500">{transaction.branch}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}