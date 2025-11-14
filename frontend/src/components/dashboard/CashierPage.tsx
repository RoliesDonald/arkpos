'use client';

import React, { useState, useEffect } from 'react';
import {
  ShoppingCart,
  Plus,
  Minus,
  Trash2,
  Search,
  Package,
  CreditCard,
  DollarSign,
  Smartphone,
  Wallet,
  X,
  Printer,
  Clock,
  User,
  Tag
} from 'lucide-react';

// Mock product data
const mockProducts = [
  { id: 1, name: 'Indomie Goreng', price: 3500, sku: 'F001', stock: 50, category: 'Food & Beverages' },
  { id: 2, name: 'Coca-Cola 500ml', price: 8000, sku: 'F002', stock: 30, category: 'Food & Beverages' },
  { id: 3, name: 'Pocari Sweat 350ml', price: 7000, sku: 'F003', stock: 45, category: 'Food & Beverages' },
  { id: 4, name: 'Sarden ABC', price: 15000, sku: 'F004', stock: 20, category: 'Food & Beverages' },
  { id: 5, name: 'Samsung Galaxy A15', price: 5500000, sku: 'E001', stock: 10, category: 'Electronics' },
  { id: 6, name: 'Xiaomi Redmi 13', price: 3200000, sku: 'E002', stock: 15, category: 'Electronics' },
  { id: 7, name: 'Rinso Detergent', price: 25000, sku: 'H001', stock: 25, category: 'Household' },
  { id: 8, name: 'Molto Deodorant', price: 12000, sku: 'H002', stock: 40, category: 'Household' },
  { id: 9, name: 'Masker Medis', price: 5000, sku: 'HF001', stock: 100, category: 'Health' },
  { id: 10, name: 'Hand Sanitizer', price: 8000, sku: 'HF002', stock: 35, category: 'Health' }
];

interface CartItem {
  id: number;
  product: any;
  quantity: number;
  subtotal: number;
}

export default function CashierPage() {
  const [cart, setCart] = useState<CartItem[]>([]);
  const [searchTerm, setSearchTerm] = useState('');
  const [transactionId, setTransactionId] = useState('');
  const [isProcessing, setIsProcessing] = useState(false);
  const [isClient, setIsClient] = useState(false);

  useEffect(() => {
    // Generate transaction ID only on client side
    setTransactionId(`TRX${Date.now().toString().slice(-8)}`);
    setIsClient(true);
  }, []);

  // Filter products by search
  const filteredProducts = mockProducts.filter(product =>
    product.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    product.sku.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const addToCart = (product: any) => {
    setCart(prevCart => {
      const existingItem = prevCart.find(item => item.product.id === product.id);
      if (existingItem) {
        return prevCart.map(item =>
          item.product.id === product.id
            ? { ...item, quantity: item.quantity + 1, subtotal: item.subtotal + product.price }
            : item
        );
      } else {
        return [...prevCart, { id: Date.now(), product, quantity: 1, subtotal: product.price }];
      }
    });
  };

  const removeFromCart = (itemId: number) => {
    setCart(prevCart => prevCart.filter(item => item.id !== itemId));
  };

  const updateQuantity = (itemId: number, newQuantity: number) => {
    if (newQuantity < 1) {
      removeFromCart(itemId);
    } else {
      setCart(prevCart =>
        prevCart.map(item =>
          item.id === itemId
            ? { ...item, quantity: newQuantity, subtotal: item.product.price * newQuantity }
            : item
        )
      );
    }
  };

  const clearCart = () => {
    setCart([]);
  };

  const calculateTotal = () => {
    return cart.reduce((total, item) => total + item.subtotal, 0);
  };

  const calculateTax = () => {
    return Math.round(calculateTotal() * 0.11); // 11% tax
  };

  const calculateGrandTotal = () => {
    return calculateTotal() + calculateTax();
  };

  const handleCheckout = async () => {
    if (cart.length === 0) {
      alert('Cart is empty!');
      return;
    }

    setIsProcessing(true);

    // Simulate checkout process
    setTimeout(() => {
      alert(`Payment successful!\n\nTotal: Rp ${calculateGrandTotal().toLocaleString('id-ID')}\nItems: ${cart.length}`);
      clearCart();
      setIsProcessing(false);
    }, 2000);
  };

  // Show loading state until client-side is ready
  if (!isClient) {
    return (
      <div className="h-screen bg-white flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600 mx-auto"></div>
          <p className="mt-2 text-gray-600">Loading Cashier POS...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="h-screen bg-white flex flex-col">
      {/* Top Header */}
      <header className="bg-blue-600 text-white px-4 py-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <div className="flex items-center space-x-2">
              <ShoppingCart className="h-6 w-6" />
              <h1 className="text-lg font-bold">CASHIER POS</h1>
            </div>
            <div className="flex items-center space-x-4 text-sm">
              <div className="flex items-center space-x-1">
                <Clock className="h-4 w-4" />
                <span>
                  {isClient ? new Date().toLocaleString('id-ID', {
                    weekday: 'short',
                    year: 'numeric',
                    month: 'short',
                    day: 'numeric',
                    hour: '2-digit',
                    minute: '2-digit'
                  }) : ''}
                </span>
              </div>
              <div className="flex items-center space-x-1">
                <User className="h-4 w-4" />
                <span>KASIR: ADMIN</span>
              </div>
              <div className="bg-white text-blue-600 px-3 py-1 rounded font-mono text-sm font-bold">
                {transactionId || 'TRX-LOADING'}
              </div>
            </div>
          </div>
          <button
            onClick={() => window.location.href = '/dashboard'}
            className="px-3 py-1 bg-white text-blue-600 rounded hover:bg-gray-100 transition-colors text-sm font-medium"
          >
            ← KEMBALI
          </button>
        </div>
      </header>

      <div className="flex-1 flex overflow-hidden">
        {/* Left Side - Product Table */}
        <div className="flex-1 flex flex-col border-r">
          {/* Search Bar */}
          <div className="p-3 border-b bg-gray-50">
            <div className="relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 text-gray-400" />
              <input
                type="text"
                placeholder="Cari produk atau scan barcode..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full pl-10 pr-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                autoFocus
              />
            </div>
          </div>

          {/* Product Table */}
          <div className="flex-1 overflow-auto">
            <table className="w-full border-collapse">
              <thead className="bg-gray-100 sticky top-0">
                <tr>
                  <th className="border border-gray-300 px-4 py-2 text-left text-xs font-bold text-gray-700">KODE</th>
                  <th className="border border-gray-300 px-4 py-2 text-left text-xs font-bold text-gray-700">NAMA PRODUK</th>
                  <th className="border border-gray-300 px-4 py-2 text-right text-xs font-bold text-gray-700">HARGA</th>
                  <th className="border border-gray-300 px-4 py-2 text-center text-xs font-bold text-gray-700">STOK</th>
                  <th className="border border-gray-300 px-4 py-2 text-center text-xs font-bold text-gray-700">AKSI</th>
                </tr>
              </thead>
              <tbody>
                {filteredProducts.map((product) => (
                  <tr key={product.id} className="hover:bg-blue-50 transition-colors">
                    <td className="border border-gray-300 px-4 py-2 text-xs font-mono">{product.sku}</td>
                    <td className="border border-gray-300 px-4 py-2 text-xs font-medium">{product.name}</td>
                    <td className="border border-gray-300 px-4 py-2 text-xs text-right">Rp {product.price.toLocaleString('id-ID')}</td>
                    <td className="border border-gray-300 px-4 py-2 text-xs text-center">{product.stock}</td>
                    <td className="border border-gray-300 px-4 py-2 text-center">
                      <button
                        onClick={() => addToCart(product)}
                        className="bg-blue-600 text-white px-3 py-1 rounded text-xs hover:bg-blue-700 transition-colors"
                      >
                        <Plus className="h-3 w-3 inline" /> TAMBAH
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Right Side - Cart & Payment */}
        <div className="w-96 bg-white flex flex-col">
          {/* Shopping Cart */}
          <div className="flex-1 flex flex-col border-b">
            <div className="p-3 border-b bg-blue-600 text-white">
              <div className="flex items-center justify-between">
                <h2 className="font-bold">KERANJANG BELANJA</h2>
                <span className="bg-white text-blue-600 text-xs font-bold px-2 py-1 rounded-full">
                  {cart.length}
                </span>
              </div>
            </div>

            <div className="flex-1 overflow-y-auto p-3">
              {cart.length === 0 ? (
                <div className="text-center py-8 text-gray-500">
                  <ShoppingCart className="h-12 w-12 mx-auto mb-3 text-gray-300" />
                  <p className="text-sm">Keranjang kosong</p>
                </div>
              ) : (
                <div className="space-y-2">
                  {cart.map((item) => (
                    <div key={item.id} className="bg-gray-50 border rounded-lg p-3">
                      <div className="flex items-center justify-between mb-2">
                        <div className="flex-1">
                          <h4 className="font-bold text-sm text-gray-900">
                            {item.product.name}
                          </h4>
                          <p className="text-xs text-gray-500">{item.product.sku}</p>
                          <p className="text-xs font-bold text-blue-600">
                            Rp {item.product.price.toLocaleString('id-ID')}
                          </p>
                        </div>
                        <button
                          onClick={() => removeFromCart(item.id)}
                          className="text-red-500 hover:text-red-700"
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                      <div className="flex items-center justify-between">
                        <div className="flex items-center space-x-2">
                          <button
                            onClick={() => updateQuantity(item.id, item.quantity - 1)}
                            className="w-6 h-6 rounded bg-gray-200 hover:bg-gray-300 flex items-center justify-center"
                          >
                            <Minus className="h-3 w-3" />
                          </button>
                          <span className="text-sm font-bold w-8 text-center">
                            {item.quantity}
                          </span>
                          <button
                            onClick={() => updateQuantity(item.id, item.quantity + 1)}
                            className="w-6 h-6 rounded bg-gray-200 hover:bg-gray-300 flex items-center justify-center"
                          >
                            <Plus className="h-3 w-3" />
                          </button>
                        </div>
                        <div className="text-sm font-bold text-gray-900">
                          Rp {item.subtotal.toLocaleString('id-ID')}
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              )}
            </div>

            {/* Cart Summary */}
            <div className="p-3 border-t bg-gray-100">
              <div className="space-y-1">
                <div className="flex justify-between text-sm">
                  <span className="font-medium">SUBTOTAL:</span>
                  <span className="font-bold">Rp {calculateTotal().toLocaleString('id-ID')}</span>
                </div>
                <div className="flex justify-between text-sm">
                  <span className="font-medium">PAJAK (11%):</span>
                  <span className="font-bold">Rp {calculateTax().toLocaleString('id-ID')}</span>
                </div>
                <div className="flex justify-between text-lg font-bold border-t pt-1">
                  <span>TOTAL:</span>
                  <span className="text-blue-600">Rp {calculateGrandTotal().toLocaleString('id-ID')}</span>
                </div>
              </div>
            </div>
          </div>

          {/* Action Buttons */}
          <div className="p-3 space-y-2">
            <button
              onClick={clearCart}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50 transition-colors font-medium text-sm"
              disabled={cart.length === 0}
            >
              <Trash2 className="h-4 w-4 inline mr-2" />
              KOSONGKAN KERANJANG
            </button>
            <button
              onClick={handleCheckout}
              className="w-full px-4 py-3 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed font-bold"
              disabled={cart.length === 0 || isProcessing}
            >
              {isProcessing ? (
                <span className="flex items-center justify-center">
                  <div className="animate-spin rounded-full h-4 w-4 border-2 border-b-2 border-white mr-2"></div>
                  MEMPROSES...
                </span>
              ) : (
                <span className="flex items-center justify-center">
                  <Printer className="h-4 w-4 mr-2" />
                  BAYAR & CETAK
                </span>
              )}
            </button>
          </div>

          {/* Quick Actions */}
          <div className="p-3 border-t">
            <div className="grid grid-cols-2 gap-2">
              <button className="px-3 py-2 bg-orange-600 text-white rounded-lg hover:bg-orange-700 text-sm font-medium transition-colors">
                <Tag className="h-4 w-4 inline mr-1" />
                DISKON
              </button>
              <button className="px-3 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 text-sm font-medium transition-colors">
                <User className="h-4 w-4 inline mr-1" />
                PELANGGAN
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}