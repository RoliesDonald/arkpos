'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useAuthActions } from '@/hooks/use-auth';
import { Branch, BranchFormData, BranchTableFilters } from '@/types/branch';
import { branchService } from '@/services/branch.service';
import { BranchTable } from '@/components/branches/branch-table';
import { BranchForm } from '@/components/branches/branch-form';
import { BranchDetails } from '@/components/branches/branch-details';
import { BranchDeleteDialog } from '@/components/branches/branch-delete-dialog';
// import { toast } from 'sonner'; // Using simple alerts for now

export default function BranchesPage() {
  const { isSuperAdmin } = useAuthActions();

  // State management
  const [branches, setBranches] = useState<Branch[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Pagination
  const [pagination, setPagination] = useState({
    page: 1,
    limit: 10,
    total: 0,
    totalPages: 0,
  });

  // Filters
  const [filters, setFilters] = useState<BranchTableFilters>({
    page: 1,
    limit: 10,
  });

  // Modal states
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showEditModal, setShowEditModal] = useState(false);
  const [showDetailsModal, setShowDetailsModal] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [selectedBranch, setSelectedBranch] = useState<Branch | null>(null);
  const [submitting, setSubmitting] = useState(false);

  // Redirect if not Super Admin
  useEffect(() => {
    if (!isSuperAdmin()) {
      window.location.href = '/dashboard';
      return;
    }
  }, [isSuperAdmin]);

  // Fetch branches
  const fetchBranches = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);

      const response = await branchService.getBranches(filters);
      setBranches(response.data);
      setPagination({
        page: response.page,
        limit: response.limit,
        total: response.total,
        totalPages: Math.ceil(response.total / response.limit),
      });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch branches');
      alert('Failed to load branches');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchBranches();
  }, [fetchBranches]);

  // Event handlers
  const handleFiltersChange = (newFilters: BranchTableFilters) => {
    setFilters(newFilters);
  };

  const handlePageChange = (page: number) => {
    setFilters(prev => ({ ...prev, page }));
  };

  const handleEditBranch = (branch: Branch | null) => {
    setSelectedBranch(branch);
    setShowEditModal(true);
    setShowCreateModal(false);
    setShowDetailsModal(false);
  };

  const handleViewBranch = (branch: Branch) => {
    setSelectedBranch(branch);
    setShowDetailsModal(true);
    setShowEditModal(false);
    setShowCreateModal(false);
  };

  const handleDeleteBranch = (branch: Branch) => {
    setSelectedBranch(branch);
    setShowDeleteModal(true);
  };

  const handleFormSubmit = async (data: BranchFormData) => {
    setSubmitting(true);
    try {
      const isEdit = !!selectedBranch;

      if (isEdit) {
        const updateData = {
          name: data.name,
          address: data.address,
          phone: data.phone,
          email: data.email,
          business_hours: branchService.stringifyBusinessHours(data.business_hours),
          tax_rate: parseFloat(data.tax_rate) / 100,
          status: data.status,
        };

        await branchService.updateBranch(selectedBranch!.id, updateData);
        alert('Branch updated successfully');
      } else {
        const createData = {
          code: data.code,
          name: data.name,
          address: data.address,
          phone: data.phone,
          email: data.email,
          business_hours: branchService.stringifyBusinessHours(data.business_hours),
          tax_rate: parseFloat(data.tax_rate) / 100,
          status: data.status,
        };

        await branchService.createBranch(createData);
        alert('Branch created successfully');
      }

      // Close modal and refresh data
      setShowCreateModal(false);
      setShowEditModal(false);
      setSelectedBranch(null);
      await fetchBranches();
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Operation failed';
      alert(errorMessage);
      throw err; // Re-throw to let form component handle validation errors
    } finally {
      setSubmitting(false);
    }
  };

  const handleDeleteConfirm = async (branch: Branch) => {
    try {
      await branchService.deleteBranch(branch.id);
      alert('Branch deleted successfully');
      setShowDeleteModal(false);
      setSelectedBranch(null);
      await fetchBranches();
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Failed to delete branch';
      alert(errorMessage);
      throw err;
    }
  };

  const handleModalClose = () => {
    setShowCreateModal(false);
    setShowEditModal(false);
    setShowDetailsModal(false);
    setShowDeleteModal(false);
    setSelectedBranch(null);
  };

  // Early return if not Super Admin
  if (!isSuperAdmin()) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <h1 className="text-2xl font-bold text-gray-900 mb-2">Access Denied</h1>
          <p className="text-gray-600 mb-4">You don't have permission to access this page.</p>
          <button
            onClick={() => window.location.href = '/dashboard'}
            className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
          >
            Return to Dashboard
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <div className="bg-white shadow-sm border-b">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between items-center h-16">
            <div className="flex items-center">
              <h1 className="text-xl font-semibold text-gray-900">Branch Management</h1>
              <span className="ml-4 text-sm text-gray-500">
                Manage your store locations and branches
              </span>
            </div>
            <button
              onClick={() => window.location.href = '/dashboard'}
              className="px-4 py-2 text-sm text-gray-600 hover:text-gray-900"
            >
              Back to Dashboard
            </button>
          </div>
        </div>
      </div>

      {/* Main Content */}
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Error State */}
        {error && (
          <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-lg">
            <div className="flex">
              <div className="flex-shrink-0">
                <svg className="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                  <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clipRule="evenodd" />
                </svg>
              </div>
              <div className="ml-3">
                <h3 className="text-sm font-medium text-red-800">Error loading branches</h3>
                <div className="mt-2 text-sm text-red-700">
                  {error}
                </div>
                <div className="mt-4">
                  <button
                    onClick={fetchBranches}
                    className="text-sm font-medium text-red-800 hover:text-red-700 underline"
                  >
                    Try again
                  </button>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Branch Table */}
        <BranchTable
          branches={branches}
          loading={loading}
          filters={filters}
          onFiltersChange={handleFiltersChange}
          onEdit={handleEditBranch}
          onDelete={handleDeleteBranch}
          onView={handleViewBranch}
          pagination={pagination}
          onPageChange={handlePageChange}
        />

        {/* Create/Edit Modal */}
        {(showCreateModal || showEditModal) && (
          <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
            <div className="bg-white rounded-lg max-w-4xl w-full max-h-[90vh] overflow-y-auto">
              <BranchForm
                branch={selectedBranch}
                onSubmit={handleFormSubmit}
                onCancel={handleModalClose}
                isLoading={submitting}
                title={selectedBranch ? 'Edit Branch' : 'Create New Branch'}
                description={
                  selectedBranch
                    ? 'Update the branch information below.'
                    : 'Fill in the details to create a new branch.'
                }
              />
            </div>
          </div>
        )}

        {/* Details Modal */}
        {showDetailsModal && (
          <BranchDetails
            branch={selectedBranch}
            open={showDetailsModal}
            onClose={handleModalClose}
            onEdit={handleEditBranch}
          />
        )}

        {/* Delete Confirmation Modal */}
        {showDeleteModal && (
          <BranchDeleteDialog
            branch={selectedBranch}
            open={showDeleteModal}
            onClose={handleModalClose}
            onConfirm={handleDeleteConfirm}
          />
        )}
      </div>
    </div>
  );
}