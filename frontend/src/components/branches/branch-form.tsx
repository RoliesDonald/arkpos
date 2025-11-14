'use client';

import React, { useState, useEffect } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Branch, BranchFormData, BusinessHours } from '@/types/branch'; // BranchStatus is unused
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Switch } from '@/components/ui/switch';
// import { Trash2, Plus } from 'lucide-react'; // Unused imports

const branchFormSchema = z.object({
  code: z.string().min(1, 'Branch code is required'),
  name: z.string().min(3, 'Branch name must be at least 3 characters'),
  address: z.string().optional(),
  phone: z.string().optional(),
  email: z.string().email('Please enter a valid email').optional().or(z.literal('')),
  tax_rate: z.string().refine((val) => {
    const num = parseFloat(val);
    return !isNaN(num) && num >= 0 && num <= 1;
  }, 'Tax rate must be between 0 and 1'),
  status: z.enum(['active', 'inactive', 'suspended'] as const),
});

type BranchFormValues = z.infer<typeof branchFormSchema>;

interface BranchFormProps {
  branch?: Branch | null;
  onSubmit: (data: BranchFormData) => Promise<void>;
  onCancel: () => void;
  isLoading?: boolean;
  title: string;
  description?: string;
}

const defaultBusinessHours: BusinessHours = {
  monday: { open: '09:00', close: '18:00', closed: false },
  tuesday: { open: '09:00', close: '18:00', closed: false },
  wednesday: { open: '09:00', close: '18:00', closed: false },
  thursday: { open: '09:00', close: '18:00', closed: false },
  friday: { open: '09:00', close: '18:00', closed: false },
  saturday: { open: '09:00', close: '14:00', closed: false },
  sunday: { open: '09:00', close: '17:00', closed: true },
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

export function BranchForm({ branch, onSubmit, onCancel, isLoading = false, title, description }: BranchFormProps) {
  const [businessHours, setBusinessHours] = useState<BusinessHours>(defaultBusinessHours);

  const {
    register,
    handleSubmit,
    formState: { errors },
    setValue,
    watch,
  } = useForm<BranchFormValues>({
    resolver: zodResolver(branchFormSchema),
    defaultValues: {
      code: branch?.code || '',
      name: branch?.name || '',
      address: branch?.address || '',
      phone: branch?.phone || '',
      email: branch?.email || '',
      tax_rate: branch ? (branch.tax_rate * 100).toString() : '8.00',
      status: (branch?.status === 'deleted' ? 'active' : branch?.status) || 'active',
    },
  });

  useEffect(() => {
    if (branch?.business_hours) {
      try {
        const parsed = JSON.parse(branch.business_hours);
        setBusinessHours({ ...defaultBusinessHours, ...parsed });
      } catch (error) {
        console.warn('Failed to parse business hours:', error);
      }
    }
  }, [branch]);

  const onFormSubmit = async (data: BranchFormValues) => {
    const formData: BranchFormData = {
      ...data,
      tax_rate: data.tax_rate,
      business_hours: businessHours,
      address: data.address || '',
      phone: data.phone || '',
      email: data.email || '',
    };

    await onSubmit(formData);
  };

  const updateBusinessHours = (day: keyof BusinessHours, field: 'open' | 'close' | 'closed', value: string | boolean) => {
    setBusinessHours(prev => ({
      ...prev,
      [day]: {
        ...prev[day],
        [field]: value,
      },
    }));
  };

  const copyWeekdayHours = () => {
    const weekdayHours = businessHours.monday;
    const weekdays = ['tuesday', 'wednesday', 'thursday', 'friday'] as const;

    const newHours = { ...businessHours };
    weekdays.forEach(day => {
      newHours[day] = { ...weekdayHours };
    });

    setBusinessHours(newHours);
  };

  return (
    <Card className="w-full max-w-4xl mx-auto">
      <CardHeader>
        <CardTitle>{title}</CardTitle>
        {description && <CardDescription>{description}</CardDescription>}
      </CardHeader>
      <CardContent>
        <form onSubmit={handleSubmit(onFormSubmit)} className="space-y-6">
          {/* Basic Information */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="code">Branch Code *</Label>
              <Input
                id="code"
                {...register('code')}
                placeholder="e.g., BR001"
                disabled={isLoading || !!branch}
              />
              {errors.code && <p className="text-sm text-red-600">{errors.code.message}</p>}
            </div>

            <div className="space-y-2">
              <Label htmlFor="name">Branch Name *</Label>
              <Input
                id="name"
                {...register('name')}
                placeholder="e.g., Downtown Store"
                disabled={isLoading}
              />
              {errors.name && <p className="text-sm text-red-600">{errors.name.message}</p>}
            </div>
          </div>

          {/* Contact Information */}
          <div className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="address">Address</Label>
              <Input
                id="address"
                {...register('address')}
                placeholder="123 Main St, City, State 12345"
                disabled={isLoading}
              />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="phone">Phone Number</Label>
                <Input
                  id="phone"
                  {...register('phone')}
                  placeholder="(555) 123-4567"
                  disabled={isLoading}
                />
                {errors.phone && <p className="text-sm text-red-600">{errors.phone.message}</p>}
              </div>

              <div className="space-y-2">
                <Label htmlFor="email">Email Address</Label>
                <Input
                  id="email"
                  type="email"
                  {...register('email')}
                  placeholder="branch@example.com"
                  disabled={isLoading}
                />
                {errors.email && <p className="text-sm text-red-600">{errors.email.message}</p>}
              </div>
            </div>
          </div>

          {/* Business Settings */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="tax_rate">Tax Rate (%)</Label>
              <Input
                id="tax_rate"
                {...register('tax_rate')}
                placeholder="8.00"
                disabled={isLoading}
              />
              {errors.tax_rate && <p className="text-sm text-red-600">{errors.tax_rate.message}</p>}
            </div>

            <div className="space-y-2">
              <Label htmlFor="status">Status</Label>
              <Select
                value={watch('status')}
                onValueChange={(value) => setValue('status', value as 'active' | 'inactive' | 'suspended')}
                disabled={isLoading}
              >
                <SelectTrigger>
                  <SelectValue placeholder="Select status" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="active">Active</SelectItem>
                  <SelectItem value="inactive">Inactive</SelectItem>
                  <SelectItem value="suspended">Suspended</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          {/* Business Hours */}
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <Label>Business Hours</Label>
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={copyWeekdayHours}
                disabled={isLoading}
              >
                Copy Mon-Fri
              </Button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {(Object.keys(dayNames) as Array<keyof BusinessHours>).map((day) => {
                const hours = businessHours[day];
                const isClosed = hours.closed;

                return (
                  <div key={day} className="border rounded-lg p-3 space-y-3">
                    <div className="flex justify-between items-center">
                      <Label className="font-medium">{dayNames[day]}</Label>
                      <Switch
                        checked={!isClosed}
                        onCheckedChange={(checked) =>
                          updateBusinessHours(day, 'closed', !checked)
                        }
                        disabled={isLoading}
                      />
                    </div>

                    {!isClosed && (
                      <div className="grid grid-cols-2 gap-2">
                        <div className="space-y-1">
                          <Label className="text-xs">Open</Label>
                          <Input
                            type="time"
                            value={hours.open}
                            onChange={(e) => updateBusinessHours(day, 'open', e.target.value)}
                            disabled={isLoading}
                            className="h-8 text-sm"
                          />
                        </div>
                        <div className="space-y-1">
                          <Label className="text-xs">Close</Label>
                          <Input
                            type="time"
                            value={hours.close}
                            onChange={(e) => updateBusinessHours(day, 'close', e.target.value)}
                            disabled={isLoading}
                            className="h-8 text-sm"
                          />
                        </div>
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          {/* Form Actions */}
          <div className="flex justify-end space-x-3 pt-6 border-t">
            <Button
              type="button"
              variant="outline"
              onClick={onCancel}
              disabled={isLoading}
            >
              Cancel
            </Button>
            <Button
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? 'Saving...' : branch ? 'Update Branch' : 'Create Branch'}
            </Button>
          </div>
        </form>
      </CardContent>
    </Card>
  );
}