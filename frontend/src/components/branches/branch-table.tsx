'use client';

import React, { useState } from 'react';
import { Branch, BranchStatus, BranchTableFilters } from '@/types/branch';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import {
  Search,
  Filter,
  Edit,
  Trash2,
  MoreHorizontal,
  ChevronLeft,
  ChevronRight,
  Eye,
  Phone,
  Mail,
  MapPin,
} from 'lucide-react';
// import { branchService } from '@/services/branch.service'; // Unused import

interface BranchTableProps {
  branches: Branch[];
  loading: boolean;
  filters: BranchTableFilters;
  onFiltersChange: (filters: BranchTableFilters) => void;
  onEdit: (branch: Branch | null) => void;
  onDelete: (branch: Branch) => void;
  onView: (branch: Branch) => void;
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
  onPageChange: (page: number) => void;
}

const statusColors = {
  active: 'bg-green-100 text-green-800',
  inactive: 'bg-gray-100 text-gray-800',
  suspended: 'bg-yellow-100 text-yellow-800',
  deleted: 'bg-red-100 text-red-800',
};

const statusLabels = {
  active: 'Active',
  inactive: 'Inactive',
  suspended: 'Suspended',
  deleted: 'Deleted',
};

export function BranchTable({
  branches,
  loading,
  filters,
  onFiltersChange,
  onEdit,
  onDelete,
  onView,
  pagination,
  onPageChange,
}: BranchTableProps) {
  const [searchTerm, setSearchTerm] = useState(filters.search || '');

  const handleSearch = (value: string) => {
    setSearchTerm(value);
    onFiltersChange({ ...filters, search: value, page: 1 });
  };

  const handleStatusFilter = (status: BranchStatus | '') => {
    onFiltersChange({
      ...filters,
      status: status || undefined,
      page: 1,
    });
  };

  const formatBusinessHours = (businessHoursJson?: string) => {
    if (!businessHoursJson) return 'Not set';

    try {
      const hours = JSON.parse(businessHoursJson);
      const openDays = Object.entries(hours)
        .filter(([, config]: [string, any]) => !config.closed)
        .map(([day]) => day.charAt(0).toUpperCase() + day.slice(1, 3));

      return openDays.length > 0 ? `${openDays.join(', ')} open` : 'Closed all days';
    } catch {
      return 'Invalid format';
    }
  };

  const getStatusBadge = (status: BranchStatus) => {
    return <Badge className={statusColors[status]}>{statusLabels[status]}</Badge>;
  };

  if (loading) {
    return (
      <Card>
        <CardHeader>
          <CardTitle>Loading Branches</CardTitle>
          <CardDescription>Please wait while we fetch the branch data...</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-3">
            {[...Array(5)].map((_, i) => (
              <div key={i} className="h-16 bg-gray-100 rounded animate-pulse" />
            ))}
          </div>
        </CardContent>
      </Card>
    );
  }

  return (
    <Card>
      <CardHeader>
        <div className="flex justify-between items-center">
          <div>
            <CardTitle>Branches</CardTitle>
            <CardDescription>
              {pagination.total} {pagination.total === 1 ? 'branch' : 'branches'} found
            </CardDescription>
          </div>
          <Button onClick={() => onEdit(null)}>Add New Branch</Button>
        </div>

        {/* Filters */}
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="relative flex-1">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 h-4 w-4" />
            <Input
              placeholder="Search branches..."
              value={searchTerm}
              onChange={e => handleSearch(e.target.value)}
              className="pl-10"
            />
          </div>

          <div className="flex gap-2">
            <Button
              variant={filters.status ? 'default' : 'outline'}
              size="sm"
              onClick={() => handleStatusFilter('')}
            >
              All
            </Button>
            <Button
              variant={filters.status === 'active' ? 'default' : 'outline'}
              size="sm"
              onClick={() => handleStatusFilter('active')}
            >
              Active
            </Button>
            <Button
              variant={filters.status === 'inactive' ? 'default' : 'outline'}
              size="sm"
              onClick={() => handleStatusFilter('inactive')}
            >
              Inactive
            </Button>
            <Button
              variant={filters.status === 'suspended' ? 'default' : 'outline'}
              size="sm"
              onClick={() => handleStatusFilter('suspended')}
            >
              Suspended
            </Button>
          </div>
        </div>
      </CardHeader>

      <CardContent>
        {branches.length === 0 ? (
          <div className="text-center py-12">
            <div className="mx-auto h-12 w-12 rounded-full bg-gray-100 flex items-center justify-center mb-4">
              <Filter className="h-6 w-6 text-gray-400" />
            </div>
            <h3 className="text-lg font-medium text-gray-900 mb-2">No branches found</h3>
            <p className="text-gray-500 mb-4">
              {filters.search || filters.status
                ? 'Try adjusting your search or filters'
                : 'Get started by creating your first branch'}
            </p>
            {!filters.search && !filters.status && (
              <Button onClick={() => onEdit(null)}>Create Branch</Button>
            )}
          </div>
        ) : (
          <div className="space-y-4">
            {/* Table */}
            <div className="rounded-md border">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Branch</TableHead>
                    <TableHead>Contact Information</TableHead>
                    <TableHead>Business Hours</TableHead>
                    <TableHead>Tax Rate</TableHead>
                    <TableHead>Status</TableHead>
                    <TableHead className="w-[70px]">Actions</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {branches.map(branch => (
                    <TableRow key={branch.id} className="hover:bg-gray-50">
                      <TableCell>
                        <div>
                          <div className="font-medium text-gray-900">{branch.name}</div>
                          <div className="text-sm text-gray-500">Code: {branch.code}</div>
                        </div>
                      </TableCell>

                      <TableCell>
                        <div className="space-y-1">
                          {branch.address && (
                            <div className="flex items-center text-sm text-gray-600">
                              <MapPin className="h-3 w-3 mr-1" />
                              {branch.address.length > 30
                                ? `${branch.address.substring(0, 30)}...`
                                : branch.address}
                            </div>
                          )}
                          {branch.phone && (
                            <div className="flex items-center text-sm text-gray-600">
                              <Phone className="h-3 w-3 mr-1" />
                              {branch.phone}
                            </div>
                          )}
                          {branch.email && (
                            <div className="flex items-center text-sm text-gray-600">
                              <Mail className="h-3 w-3 mr-1" />
                              {branch.email}
                            </div>
                          )}
                        </div>
                      </TableCell>

                      <TableCell>
                        <div className="text-sm text-gray-900">
                          {formatBusinessHours(branch.business_hours)}
                        </div>
                      </TableCell>

                      <TableCell>
                        <div className="text-sm font-medium text-gray-900">
                          {(branch.tax_rate * 100).toFixed(2)}%
                        </div>
                      </TableCell>

                      <TableCell>{getStatusBadge(branch.status)}</TableCell>

                      <TableCell>
                        <DropdownMenu>
                          <DropdownMenuTrigger asChild>
                            <Button variant="ghost" size="sm">
                              <MoreHorizontal className="h-4 w-4" />
                            </Button>
                          </DropdownMenuTrigger>
                          <DropdownMenuContent align="end">
                            <DropdownMenuLabel>Actions</DropdownMenuLabel>
                            <DropdownMenuItem onClick={() => onView(branch)}>
                              <Eye className="h-4 w-4 mr-2" />
                              View Details
                            </DropdownMenuItem>
                            <DropdownMenuItem onClick={() => onEdit(branch)}>
                              <Edit className="h-4 w-4 mr-2" />
                              Edit Branch
                            </DropdownMenuItem>
                            <DropdownMenuSeparator />
                            <DropdownMenuItem
                              onClick={() => onDelete(branch)}
                              className="text-red-600"
                            >
                              <Trash2 className="h-4 w-4 mr-2" />
                              Delete Branch
                            </DropdownMenuItem>
                          </DropdownMenuContent>
                        </DropdownMenu>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>

            {/* Pagination */}
            {pagination.totalPages > 1 && (
              <div className="flex items-center justify-between">
                <div className="text-sm text-gray-700">
                  Showing {(pagination.page - 1) * pagination.limit + 1} to{' '}
                  {Math.min(pagination.page * pagination.limit, pagination.total)} of{' '}
                  {pagination.total} results
                </div>

                <div className="flex items-center space-x-2">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => onPageChange(pagination.page - 1)}
                    disabled={pagination.page <= 1}
                  >
                    <ChevronLeft className="h-4 w-4" />
                    Previous
                  </Button>

                  <div className="flex items-center space-x-1">
                    {Array.from({ length: Math.min(5, pagination.totalPages) }, (_, i) => {
                      const pageNum = i + 1;
                      const isActive = pageNum === pagination.page;

                      return (
                        <Button
                          key={pageNum}
                          variant={isActive ? 'default' : 'outline'}
                          size="sm"
                          onClick={() => onPageChange(pageNum)}
                          className="w-8 h-8 p-0"
                        >
                          {pageNum}
                        </Button>
                      );
                    })}
                  </div>

                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => onPageChange(pagination.page + 1)}
                    disabled={pagination.page >= pagination.totalPages}
                  >
                    Next
                    <ChevronRight className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            )}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
