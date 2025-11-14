import { apiClient, endpoints } from '@/lib/api';
import {
  Branch,
  BranchCreateRequest,
  BranchUpdateRequest,
  BranchListResponse,
  BranchTableFilters,
  BusinessHours,
} from '@/types/branch';

export class BranchService {
  /**
   * Get a paginated list of branches
   */
  async getBranches(filters: BranchTableFilters = {}): Promise<BranchListResponse> {
    const params = new URLSearchParams();

    if (filters.page) params.append('page', filters.page.toString());
    if (filters.limit) params.append('limit', filters.limit.toString());
    if (filters.search) params.append('search', filters.search);
    if (filters.status) params.append('status', filters.status);

    const response = await apiClient.get<BranchListResponse>(
      `${endpoints.branches.list}?${params.toString()}`
    );

    if (!response.success || !response.data) {
      throw new Error(response.message || 'Failed to fetch branches');
    }

    return response.data;
  }

  /**
   * Get a single branch by ID
   */
  async getBranch(id: number): Promise<Branch> {
    const response = await apiClient.get<Branch>(endpoints.branches.get(id.toString()));

    if (!response.success || !response.data) {
      throw new Error(response.message || 'Failed to fetch branch');
    }

    return response.data;
  }

  /**
   * Create a new branch
   */
  async createBranch(data: BranchCreateRequest): Promise<Branch> {
    const response = await apiClient.post<Branch>(endpoints.branches.create, data);

    if (!response.success || !response.data) {
      throw new Error(response.message || 'Failed to create branch');
    }

    return response.data;
  }

  /**
   * Update an existing branch
   */
  async updateBranch(id: number, data: BranchUpdateRequest): Promise<Branch> {
    const response = await apiClient.put<Branch>(endpoints.branches.update(id.toString()), data);

    if (!response.success || !response.data) {
      throw new Error(response.message || 'Failed to update branch');
    }

    return response.data;
  }

  /**
   * Delete a branch (soft delete)
   */
  async deleteBranch(id: number): Promise<void> {
    const response = await apiClient.delete<void>(endpoints.branches.delete(id.toString()));

    if (!response.success) {
      throw new Error(response.message || 'Failed to delete branch');
    }
  }

  /**
   * Parse business hours from JSON string to object
   */
  parseBusinessHours(businessHoursJson?: string): BusinessHours {
    if (!businessHoursJson) {
      return this.getDefaultBusinessHours();
    }

    try {
      const parsed = JSON.parse(businessHoursJson);
      return { ...this.getDefaultBusinessHours(), ...parsed };
    } catch (error) {
      console.warn('Failed to parse business hours, using defaults:', error);
      return this.getDefaultBusinessHours();
    }
  }

  /**
   * Convert business hours object to JSON string
   */
  stringifyBusinessHours(businessHours: BusinessHours): string {
    return JSON.stringify(businessHours);
  }

  /**
   * Get default business hours (Mon-Fri 9AM-6PM, Sat 9AM-2PM, Sun closed)
   */
  private getDefaultBusinessHours(): BusinessHours {
    return {
      monday: { open: '09:00', close: '18:00', closed: false },
      tuesday: { open: '09:00', close: '18:00', closed: false },
      wednesday: { open: '09:00', close: '18:00', closed: false },
      thursday: { open: '09:00', close: '18:00', closed: false },
      friday: { open: '09:00', close: '18:00', closed: false },
      saturday: { open: '09:00', close: '14:00', closed: false },
      sunday: { open: '09:00', close: '17:00', closed: true },
    };
  }

  /**
   * Validate branch form data
   */
  validateBranchData(data: Partial<BranchCreateRequest | BranchUpdateRequest>): string[] {
    const errors: string[] = [];

    if ('name' in data && (!data.name || data.name.trim().length < 3)) {
      errors.push('Branch name must be at least 3 characters long');
    }

    if ('code' in data && (!data.code || data.code.trim().length === 0)) {
      errors.push('Branch code is required');
    }

    if ('email' in data && data.email && !this.isValidEmail(data.email)) {
      errors.push('Please enter a valid email address');
    }

    if ('phone' in data && data.phone && !this.isValidPhone(data.phone)) {
      errors.push('Please enter a valid phone number');
    }

    if ('tax_rate' in data && data.tax_rate !== undefined &&
        (data.tax_rate < 0 || data.tax_rate > 1)) {
      errors.push('Tax rate must be between 0 and 1');
    }

    return errors;
  }

  /**
   * Validate email format
   */
  private isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  /**
   * Validate phone number format
   */
  private isValidPhone(phone: string): boolean {
    // Remove all non-digit characters
    const cleanPhone = phone.replace(/\D/g, '');
    // Check if it has a reasonable number of digits (7-15)
    return cleanPhone.length >= 7 && cleanPhone.length <= 15;
  }

  /**
   * Format branch data for display
   */
  formatBranchDisplay(branch: Branch): {
    statusColor: string;
    statusText: string;
    formattedTaxRate: string;
    businessHoursDisplay: string;
  } {
    return {
      statusColor: this.getStatusColor(branch.status),
      statusText: this.getStatusText(branch.status),
      formattedTaxRate: `${(branch.tax_rate * 100).toFixed(2)}%`,
      businessHoursDisplay: this.formatBusinessHoursDisplay(branch.business_hours),
    };
  }

  /**
   * Get status color for UI display
   */
  private getStatusColor(status: string): string {
    switch (status) {
      case 'active':
        return 'text-green-600 bg-green-50';
      case 'inactive':
        return 'text-gray-600 bg-gray-50';
      case 'suspended':
        return 'text-yellow-600 bg-yellow-50';
      case 'deleted':
        return 'text-red-600 bg-red-50';
      default:
        return 'text-gray-600 bg-gray-50';
    }
  }

  /**
   * Get status text for display
   */
  private getStatusText(status: string): string {
    switch (status) {
      case 'active':
        return 'Active';
      case 'inactive':
        return 'Inactive';
      case 'suspended':
        return 'Suspended';
      case 'deleted':
        return 'Deleted';
      default:
        return status;
    }
  }

  /**
   * Format business hours for display
   */
  private formatBusinessHoursDisplay(businessHoursJson?: string): string {
    const businessHours = this.parseBusinessHours(businessHoursJson);
    const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

    const openDays = days.filter(day => {
      const hours = businessHours[day as keyof BusinessHours];
      return !hours.closed;
    });

    if (openDays.length === 0) {
      return 'Closed all days';
    }

    if (openDays.length === 7) {
      const hours = businessHours.monday;
      return `Daily: ${hours.open} - ${hours.close}`;
    }

    return `${openDays.length} days open`;
  }
}

// Export singleton instance
export const branchService = new BranchService();
export default branchService;