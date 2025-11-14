# 📝 Product Requirements Document (PRD): Multi-Store POS System (Retail & Inventory)

## 1. Introduction

### 1.1. Product Vision
To create a **centralized, scalable, and secure** POS platform that enables retail business owners to manage sales, inventory, and financial operations across multiple branch stores from a single central dashboard.

### 1.2. Organizational Structure
The system supports a Multi-Store hierarchy with centralized and distributed roles.

---

## 2. User Roles

| Role | Level | Primary Task Focus |
| :--- | :--- | :--- |
| **Super Admin** | Central | System settings, branch management, access rights, and comprehensive monitoring. **Can view all pages.** |
| **Admin** | Branch/Central | Oversight of transactions, inventory, operational reports, and restock requests. |
| **Accountant** | Central/Branch | Financial data management, profit and loss reports, tax reports and accounting integration. |
| **Store Manager** | Branch | Daily store operations, cashier staff management, and display/sales management. |
| **Warehouse Manager** | Branch | Physical warehouse management, control of incoming/outgoing stock, and inventory transfers. |
| **Cashier** | Branch | Sales transaction process (POS), returns, and till closing. |

---

## 3. Functional Requirements

### 3.1. Central Features (Super Admin & Global Monitoring)

| ID | Requirement | Priority | Primary Role |
| :--- | :--- | :--- | :--- |
| **FR-P.1** | **Branch Management:** The Super Admin must be able to **add, edit, and deactivate** new branch stores. | High | Super Admin |
| **FR-P.2** | **Central Dashboard:** The dashboard must display a **performance summary** (sales, stock, and traffic) from **all stores** in *real-time*. | High | Super Admin |
| **FR-P.3** | **Role & Permission Management (RBAC):** The Super Admin must be able to **manage all *user roles*** and set granular *permissions*. | Critical | Super Admin |

### 3.2. Inventory & Warehouse Features (Multi-Store Inventory)

| ID | Requirement | Priority | Primary Role |
| :--- | :--- | :--- | :--- |
| **FR-I.1** | **Isolated Stock:** Each Branch Store must have its **own warehouse** and **separate stock records**. | Critical | All |
| **FR-I.2** | **Minimum Stock Alert:** The system must automatically trigger a **Minimum Stock Alert** when the inventory level of an SKU in the Branch Warehouse reaches a defined threshold. | High | Admin, Warehouse Manager |
| **FR-I.3** | **Reorder Request:** Branch Admin/Warehouse Manager must be able to create and submit **Reorder Requests** to Central or Suppliers. | High | Admin, Warehouse Manager |
| **FR-I.4** | **Stock Transfer Log:** The system must record and display a **Stock Transfer Log** (between warehouses or from Central to Branch). | High | Admin, Warehouse Manager |
| **FR-I.5** | **Stock Movement:** Admin and Warehouse Manager can view reports that record **stock movements** (receipts, issues, transfers, and adjustments). | High | Admin, Warehouse Manager |

### 3.3. Transaction & Reporting Features

| ID | Requirement | Priority | Primary Role |
| :--- | :--- | :--- | :--- |
| **FR-T.1** | **POS Interface:** The POS interface must be *user-friendly* and allow the Cashier to process sales, discounts, and various payment methods. | High | Cashier |
| **FR-T.2** | **Transaction Logging:** The Admin must be able to **view all sales transactions** occurring in their branch (or all transactions if Central Admin). | High | Admin, Store Manager |
| **FR-A.1** | **Sales Reports:** Provide daily, weekly, and monthly sales reports based on product, cashier, and branch. | High | Admin, Accountant, Store Manager |
| **FR-A.2** | **Financial Reports:** The Accountant must be able to access P&L (Profit & Loss), Accounts Receivable, and Accounts Payable reports. | High | Accountant |

---

## 4. Role and Permission Matrix

**Special Note:** The **Super Admin** permission is **Write/Read** for all modules and data across the entire system.

| Module/Feature | Admin | Accountant | Store Manager | Warehouse Manager | Cashier |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Branch Management** | Read (Own Branch) | - | - | - | - |
| **User Management** | Read | - | - | - | - |
| **Central Dashboard (Global)**| Read | Read | - | - | - |
| **Branch Dashboard** | Read | - | Read | - | - |
| **Sales Process (POS)**| - | - | - | - | Write/Read |
| **View Transactions** | Read Branch | Read Branch | Read Branch | - | Read (Own) |
| **View Stock Movement**| Read Branch | - | - | Read Branch | - |
| **Minimum Stock Alert** | Read | - | - | Read | - |
| **Create Reorder Request** | Write/Read | - | - | Write/Read | - |
| **Financial Reports** | Read | Read/Manage | - | - | - |


