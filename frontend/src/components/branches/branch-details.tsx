'use client';

import React from 'react';
import { Branch } from '@/types/branch';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Edit, Mail, MapPin, Phone, Clock, Percent, Calendar } from 'lucide-react';
import { branchService } from '@/services/branch.service';

interface BranchDetailsProps {
  branch: Branch | null;
  open: boolean;
  onClose: () => void;
  onEdit: (branch: Branch) => void;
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

const dayNames = {
  monday: 'Monday',
  tuesday: 'Tuesday',
  wednesday: 'Wednesday',
  thursday: 'Thursday',
  friday: 'Friday',
  saturday: 'Saturday',
  sunday: 'Sunday',
};

export function BranchDetails({ branch, open, onClose, onEdit }: BranchDetailsProps) {
  if (!branch) return null;

  const businessHours = branchService.parseBusinessHours(branch.business_hours);
  const openDays = Object.entries(businessHours)
    .filter(([, config]) => !config.closed)
    .map(([day]) => dayNames[day as keyof typeof dayNames]);

  const formatAddress = (address: string) => {
    return address.split(',').map((part, index) => (
      <div key={index} className="text-gray-600">
        {part.trim()}
      </div>
    ));
  };

  return (
    <Dialog open={open} onOpenChange={onClose}>
      <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <div className="flex justify-between items-start">
            <div>
              <DialogTitle className="text-xl">{branch.name}</DialogTitle>
              <DialogDescription className="mt-1">
                Branch Code: {branch.code}
              </DialogDescription>
            </div>
            <Badge className={statusColors[branch.status as keyof typeof statusColors]}>
              {statusLabels[branch.status as keyof typeof statusLabels]}
            </Badge>
          </div>
        </DialogHeader>

        <div className="space-y-6">
          {/* Basic Information */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Basic Information</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-gray-500">Branch ID</label>
                  <p className="text-gray-900">#{branch.id}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Branch Code</label>
                  <p className="text-gray-900">{branch.code}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Tax Rate</label>
                  <div className="flex items-center text-gray-900">
                    <Percent className="h-4 w-4 mr-1" />
                    {(branch.tax_rate * 100).toFixed(2)}%
                  </div>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Status</label>
                  <Badge className={statusColors[branch.status as keyof typeof statusColors]}>
                    {statusLabels[branch.status as keyof typeof statusLabels]}
                  </Badge>
                </div>
              </div>

              <div>
                <label className="text-sm font-medium text-gray-500">Branch Name</label>
                <p className="text-gray-900 text-lg">{branch.name}</p>
              </div>
            </CardContent>
          </Card>

          {/* Contact Information */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Contact Information</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              {branch.address && (
                <div>
                  <label className="text-sm font-medium text-gray-500">Address</label>
                  <div className="flex items-start text-gray-900">
                    <MapPin className="h-4 w-4 mr-2 mt-0.5 text-gray-400" />
                    <div>{formatAddress(branch.address)}</div>
                  </div>
                </div>
              )}

              {branch.phone && (
                <div>
                  <label className="text-sm font-medium text-gray-500">Phone Number</label>
                  <div className="flex items-center text-gray-900">
                    <Phone className="h-4 w-4 mr-2 text-gray-400" />
                    {branch.phone}
                  </div>
                </div>
              )}

              {branch.email && (
                <div>
                  <label className="text-sm font-medium text-gray-500">Email Address</label>
                  <div className="flex items-center text-gray-900">
                    <Mail className="h-4 w-4 mr-2 text-gray-400" />
                    {branch.email}
                  </div>
                </div>
              )}
            </CardContent>
          </Card>

          {/* Business Hours */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Business Hours</CardTitle>
              <CardDescription>
                Currently open {openDays.length} {openDays.length === 1 ? 'day' : 'days'} per week
              </CardDescription>
            </CardHeader>
            <CardContent>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                {(Object.keys(dayNames) as Array<keyof typeof dayNames>).map((day) => {
                  const hours = businessHours[day];
                  const isClosed = hours.closed;

                  return (
                    <div key={day} className="flex justify-between items-center p-3 border rounded-lg">
                      <div className="font-medium text-gray-900">
                        {dayNames[day]}
                      </div>
                      <div className="text-sm text-gray-600">
                        {isClosed ? (
                          <span className="text-red-600 font-medium">Closed</span>
                        ) : (
                          <div className="flex items-center">
                            <Clock className="h-3 w-3 mr-1" />
                            {hours.open} - {hours.close}
                          </div>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>
            </CardContent>
          </Card>

          {/* System Information */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">System Information</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-gray-500">Created</label>
                  <div className="flex items-center text-gray-900">
                    <Calendar className="h-4 w-4 mr-2 text-gray-400" />
                    {new Date(branch.created_at).toLocaleDateString('en-US', {
                      year: 'numeric',
                      month: 'long',
                      day: 'numeric',
                      hour: '2-digit',
                      minute: '2-digit',
                    })}
                  </div>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Last Updated</label>
                  <div className="flex items-center text-gray-900">
                    <Calendar className="h-4 w-4 mr-2 text-gray-400" />
                    {new Date(branch.updated_at).toLocaleDateString('en-US', {
                      year: 'numeric',
                      month: 'long',
                      day: 'numeric',
                      hour: '2-digit',
                      minute: '2-digit',
                    })}
                  </div>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* Actions */}
          <div className="flex justify-end space-x-3 pt-4 border-t">
            <Button variant="outline" onClick={onClose}>
              Close
            </Button>
            <Button onClick={() => onEdit(branch)}>
              <Edit className="h-4 w-4 mr-2" />
              Edit Branch
            </Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}