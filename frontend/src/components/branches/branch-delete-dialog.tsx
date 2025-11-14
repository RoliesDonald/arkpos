'use client';

import React, { useState } from 'react';
import { Branch } from '@/types/branch';
import { Button } from '@/components/ui/button';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { AlertTriangle, Loader2 } from 'lucide-react';

interface BranchDeleteDialogProps {
  branch: Branch | null;
  open: boolean;
  onClose: () => void;
  onConfirm: (branch: Branch) => Promise<void>;
  isLoading?: boolean;
}

export function BranchDeleteDialog({
  branch,
  open,
  onClose,
  onConfirm,
  isLoading = false,
}: BranchDeleteDialogProps) {
  const [isDeleting, setIsDeleting] = useState(false);

  const handleConfirm = async () => {
    if (!branch) return;

    setIsDeleting(true);
    try {
      await onConfirm(branch);
      onClose();
    } catch (error) {
      // Error handling is managed by the parent component
      console.error('Failed to delete branch:', error);
    } finally {
      setIsDeleting(false);
    }
  };

  const handleClose = () => {
    if (!isDeleting && !isLoading) {
      onClose();
    }
  };

  if (!branch) return null;

  return (
    <Dialog open={open} onOpenChange={handleClose}>
      <DialogContent className="max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center text-red-600">
            <AlertTriangle className="h-5 w-5 mr-2" />
            Delete Branch
          </DialogTitle>
          <DialogDescription className="mt-2">
            Are you sure you want to delete this branch? This action cannot be undone.
          </DialogDescription>
        </DialogHeader>

        <div className="space-y-4">
          <Alert>
            <AlertTriangle className="h-4 w-4" />
            <AlertDescription>
              <strong>Warning:</strong> Deleting this branch will remove it from the system.
              Make sure this is what you want to do before confirming.
            </AlertDescription>
          </Alert>

          <div className="p-4 bg-gray-50 rounded-lg">
            <div className="space-y-2">
              <div className="text-sm">
                <span className="font-medium">Branch Name:</span> {branch.name}
              </div>
              <div className="text-sm">
                <span className="font-medium">Branch Code:</span> {branch.code}
              </div>
              {branch.address && (
                <div className="text-sm">
                  <span className="font-medium">Address:</span> {branch.address}
                </div>
              )}
              <div className="text-sm">
                <span className="font-medium">Status:</span>{' '}
                <span className={`inline-flex px-2 py-1 text-xs font-medium rounded-full ${
                  branch.status === 'active' ? 'bg-green-100 text-green-800' :
                  branch.status === 'inactive' ? 'bg-gray-100 text-gray-800' :
                  branch.status === 'suspended' ? 'bg-yellow-100 text-yellow-800' :
                  'bg-red-100 text-red-800'
                }`}>
                  {branch.status.charAt(0).toUpperCase() + branch.status.slice(1)}
                </span>
              </div>
            </div>
          </div>
        </div>

        <DialogFooter>
          <Button
            variant="outline"
            onClick={handleClose}
            disabled={isDeleting || isLoading}
          >
            Cancel
          </Button>
          <Button
            variant="destructive"
            onClick={handleConfirm}
            disabled={isDeleting || isLoading}
          >
            {isDeleting || isLoading ? (
              <>
                <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                Deleting...
              </>
            ) : (
              'Delete Branch'
            )}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}