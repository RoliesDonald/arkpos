// Branch types and interfaces for the ARKPOS system

export type BranchStatus = 'active' | 'inactive' | 'suspended' | 'deleted';

export interface Branch {
  id: number;
  code: string;
  name: string;
  address?: string;
  phone?: string;
  email?: string;
  business_hours?: string; // JSON string representing business hours
  tax_rate: number;
  status: BranchStatus;
  created_at: string;
  updated_at: string;
}

export interface BranchCreateRequest {
  code: string;
  name: string;
  address?: string;
  phone?: string;
  email?: string;
  business_hours?: string;
  tax_rate: number;
  status?: BranchStatus;
}

export interface BranchUpdateRequest {
  name?: string;
  address?: string;
  phone?: string;
  email?: string;
  business_hours?: string;
  tax_rate?: number;
  status?: BranchStatus;
}

export interface BranchListResponse {
  data: Branch[];
  total: number;
  page: number;
  limit: number;
}

export interface BusinessHours {
  monday: { open: string; close: string; closed: boolean };
  tuesday: { open: string; close: string; closed: boolean };
  wednesday: { open: string; close: string; closed: boolean };
  thursday: { open: string; close: string; closed: boolean };
  friday: { open: string; close: string; closed: boolean };
  saturday: { open: string; close: string; closed: boolean };
  sunday: { open: string; close: string; closed: boolean };
}

// Form validation types
export interface BranchFormData {
  code: string;
  name: string;
  address: string;
  phone: string;
  email: string;
  business_hours: BusinessHours;
  tax_rate: string; // String for form input, will be converted to number
  status: BranchStatus;
}

export interface BranchFormErrors {
  code?: string;
  name?: string;
  address?: string;
  phone?: string;
  email?: string;
  tax_rate?: string;
  status?: string;
  general?: string;
}

// Table display configuration
export interface BranchTableColumn {
  key: keyof Branch;
  label: string;
  sortable: boolean;
  width?: string;
}

export interface BranchTableFilters {
  search?: string;
  status?: BranchStatus;
  limit?: number;
  page?: number;
}

// UI State types
export interface BranchManagementState {
  branches: Branch[];
  loading: boolean;
  error: string | null;
  filters: BranchTableFilters;
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
  selectedBranch: Branch | null;
  showCreateModal: boolean;
  showEditModal: boolean;
  showDeleteModal: boolean;
  formData: BranchFormData;
  formErrors: BranchFormErrors;
  submitting: boolean;
}