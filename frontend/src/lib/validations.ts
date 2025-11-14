import { z } from 'zod';

// Individual day hours validation schema
export const dayHoursSchema = z.object({
  isOpen: z.boolean(),
  openTime: z
    .string()
    .regex(/^([01]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Invalid time format. Use HH:mm (24-hour format)')
    .optional(),
  closeTime: z
    .string()
    .regex(/^([01]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Invalid time format. Use HH:mm (24-hour format)')
    .optional(),
});

// Login validation schema
export const loginSchema = z.object({
  email: z
    .string()
    .min(1, 'Email is required')
    .max(100, 'Email must be 100 characters or less')
    .email('Invalid email address'),

  password: z
    .string()
    .min(1, 'Password is required')
    .max(255, 'Password must be 255 characters or less'),

  rememberMe: z.boolean().optional(),
});

// Branch creation validation schema
export const createBranchSchema = z.object({
  code: z
    .string()
    .min(1, 'Branch code is required')
    .max(50, 'Branch code must be 50 characters or less')
    .regex(
      /^[A-Z0-9_-]+$/,
      'Branch code can only contain uppercase letters, numbers, underscores, and hyphens'
    )
    .transform(val => val.toUpperCase()),

  name: z
    .string()
    .min(3, 'Branch name must be at least 3 characters')
    .max(200, 'Branch name must be 200 characters or less')
    .regex(/^[a-zA-Z0-9\s&',.-]+$/, 'Branch name contains invalid characters'),

  address: z.string().max(500, 'Address must be 500 characters or less').optional(),

  phone: z
    .string()
    .regex(/^[+]?[\d\s()-]+$/, 'Invalid phone number format')
    .max(20, 'Phone number must be 20 characters or less')
    .optional(),

  email: z
    .string()
    .email('Invalid email address')
    .max(100, 'Email must be 100 characters or less')
    .optional(),

  taxRate: z
    .number()
    .min(0, 'Tax rate must be 0 or greater')
    .max(1, 'Tax rate cannot exceed 1.0')
    .refine(
      val => {
        const decimalStr = val.toString();
        const parts = decimalStr.split('.');
        return parts.length === 1 || (parts[1] && parts[1].length <= 4);
      },
      {
        message: 'Tax rate can have maximum 4 decimal places',
      }
    ),

  status: z.enum(['active', 'inactive', 'suspended']).optional(),
});

// Branch update validation schema (partial)
export const updateBranchSchema = createBranchSchema.partial();

// Business hours validation schema
export const businessHoursSchema = z.object({
  monday: dayHoursSchema.optional(),
  tuesday: dayHoursSchema.optional(),
  wednesday: dayHoursSchema.optional(),
  thursday: dayHoursSchema.optional(),
  friday: dayHoursSchema.optional(),
  saturday: dayHoursSchema.optional(),
  sunday: dayHoursSchema.optional(),
});

// User creation validation schema
export const createUserSchema = z.object({
  username: z
    .string()
    .min(3, 'Username must be at least 3 characters')
    .max(50, 'Username must be 50 characters or less')
    .regex(
      /^[a-zA-Z0-9_@.-]+$/,
      'Username can only contain letters, numbers, and special characters (@, _, ., -)'
    ),

  email: z.string().email('Invalid email address').max(100, 'Email must be 100 characters or less'),

  firstName: z
    .string()
    .min(1, 'First name is required')
    .max(100, 'First name must be 100 characters or less')
    .regex(/^[a-zA-Z\s'-]+$/, 'First name contains invalid characters'),

  lastName: z
    .string()
    .min(1, 'Last name is required')
    .max(100, 'Last name must be 100 characters or less')
    .regex(/^[a-zA-Z\s'-]+$/, 'Last name contains invalid characters'),

  role: z.enum([
    'super_admin',
    'admin',
    'accountant',
    'store_manager',
    'warehouse_manager',
    'cashier',
  ]),

  branchId: z.string().optional(),
  branchAssignments: z.array(z.string()).default([]),
});

// Password change validation schema
export const passwordChangeSchema = z
  .object({
    currentPassword: z.string().min(1, 'Current password is required'),

    newPassword: z
      .string()
      .min(8, 'Password must be at least 8 characters long')
      .max(128, 'Password must be 128 characters or less')
      .regex(
        /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]/,
        'Password must contain at least one uppercase letter, one lowercase letter, one number, and one special character'
      ),

    confirmPassword: z.string().min(1, 'Please confirm your new password'),
  })
  .refine(data => data.newPassword === data.confirmPassword, {
    message: "Passwords don't match",
    path: ['confirmPassword'],
  });

// Password reset request validation schema
export const passwordResetRequestSchema = z.object({
  email: z.string().email('Invalid email address').max(100, 'Email must be 100 characters or less'),
});

// Password reset confirmation validation schema
export const passwordResetSchema = z
  .object({
    token: z.string().min(1, 'Reset token is required'),

    newPassword: z
      .string()
      .min(8, 'Password must be at least 8 characters long')
      .max(128, 'Password must be 128 characters or less')
      .regex(
        /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]/,
        'Password must contain at least one uppercase letter, one lowercase letter, one number, and one special character'
      ),

    confirmPassword: z.string().min(1, 'Please confirm your new password'),
  })
  .refine(data => data.newPassword === data.confirmPassword, {
    message: "Passwords don't match",
    path: ['confirmPassword'],
  });

// Search and filter validation schemas
export const searchSchema = z.object({
  query: z.string().max(100, 'Search query is too long').optional(),
  page: z.coerce.number().int().min(1, 'Page must be at least 1').default(1),
  limit: z.coerce
    .number()
    .int()
    .min(1, 'Limit must be at least 1')
    .max(100, 'Limit cannot exceed 100')
    .default(20),
  sortBy: z.string().optional(),
  sortOrder: z.enum(['asc', 'desc']).default('asc'),
});

// Export type inference from schemas
export type LoginSchema = z.infer<typeof loginSchema>;
export type CreateBranchSchema = z.infer<typeof createBranchSchema>;
export type UpdateBranchSchema = z.infer<typeof updateBranchSchema>;
export type DayHoursSchema = z.infer<typeof dayHoursSchema>;
export type BusinessHoursSchema = z.infer<typeof businessHoursSchema>;
export type CreateUserSchema = z.infer<typeof createUserSchema>;
export type PasswordChangeSchema = z.infer<typeof passwordChangeSchema>;
export type PasswordResetRequestSchema = z.infer<typeof passwordResetRequestSchema>;
export type PasswordResetSchema = z.infer<typeof passwordResetSchema>;
export type SearchSchema = z.infer<typeof searchSchema>;

// Validation helper functions
export const validateForm = <T>(
  schema: z.ZodSchema<T>,
  data: unknown
): { success: true; data: T } | { success: false; errors: Record<string, string[]> } => {
  const result = schema.safeParse(data);

  if (result.success) {
    return { success: true, data: result.data };
  }

  const errors: Record<string, string[]> = {};
  result.error.errors.forEach(error => {
    const path = error.path.join('.');
    if (!errors[path]) {
      errors[path] = [];
    }
    errors[path].push(error.message);
  });

  return { success: false, errors };
};

// Format validation errors for form display
export const formatValidationErrors = (
  errors: Record<string, string[]>
): Record<string, string> => {
  const formatted: Record<string, string> = {};
  Object.entries(errors).forEach(([field, messages]) => {
    if (messages && messages.length > 0) {
      formatted[field] = messages[0]!; // Take only the first error for each field
    }
  });
  return formatted;
};
