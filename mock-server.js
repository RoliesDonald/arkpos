const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');

const app = express();
const PORT = 3001;
const JWT_SECRET = 'your-secret-key-here';

app.use(cors());
app.use(express.json());

// Mock data
const mockUser = {
  id: '1',
  username: 'admin',
  email: 'admin@arkpos.com',
  firstName: 'Admin',
  lastName: 'User',
  role: 'super_admin',
  permissions: ['all'],
  branchId: null,
  branchAssignments: []
};

const mockBranches = [
  {
    id: '1',
    code: 'BR001',
    name: 'Main Branch',
    address: '123 Main St, City',
    phone: '+1234567890',
    email: 'main@arkpos.com',
    tax_rate: 0.08,
    status: 'active',
    business_hours: {
      monday: { isOpen: true, openTime: '09:00', closeTime: '18:00' },
      tuesday: { isOpen: true, openTime: '09:00', closeTime: '18:00' },
      wednesday: { isOpen: true, openTime: '09:00', closeTime: '18:00' },
      thursday: { isOpen: true, openTime: '09:00', closeTime: '18:00' },
      friday: { isOpen: true, openTime: '09:00', closeTime: '18:00' },
      saturday: { isOpen: false },
      sunday: { isOpen: false }
    }
  }
];

// Login endpoint
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;

  console.log('Mock login attempt:', { email, password: '***' });

  // Accept any email/password for testing
  if (email && password) {
    const token = jwt.sign(
      {
        sub: mockUser.id,
        email: mockUser.email,
        role: mockUser.role,
        permissions: mockUser.permissions,
        branchId: mockUser.branchId,
        branchAssignments: mockUser.branchAssignments
      },
      JWT_SECRET,
      { expiresIn: '1h' }
    );

    res.json({
      success: true,
      data: {
        user: mockUser,
        token: token,
        refreshToken: 'mock-refresh-token'
      },
      message: 'Login successful'
    });
  } else {
    res.status(400).json({
      success: false,
      error: 'VALIDATION_ERROR',
      message: 'Email and password are required'
    });
  }
});

// Logout endpoint
app.post('/api/auth/logout', (req, res) => {
  res.json({
    success: true,
    message: 'Logout successful'
  });
});

// Refresh token endpoint
app.post('/api/auth/refresh', (req, res) => {
  const token = jwt.sign(
    {
      sub: mockUser.id,
      email: mockUser.email,
      role: mockUser.role,
      permissions: mockUser.permissions
    },
    JWT_SECRET,
    { expiresIn: '1h' }
  );

  res.json({
    success: true,
    data: { token: token },
    message: 'Token refreshed successfully'
  });
});

// Get current user
app.get('/api/auth/me', (req, res) => {
  const authHeader = req.headers.authorization;
  if (authHeader && authHeader.startsWith('Bearer ')) {
    const token = authHeader.substring(7);
    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      res.json({
        success: true,
        data: { user: mockUser }
      });
    } catch (error) {
      res.status(401).json({
        success: false,
        error: 'INVALID_TOKEN',
        message: 'Invalid or expired token'
      });
    }
  } else {
    res.status(401).json({
      success: false,
      error: 'NO_TOKEN',
      message: 'No token provided'
    });
  }
});

// Get branches
app.get('/api/branches', (req, res) => {
  res.json({
    success: true,
    data: {
      branches: mockBranches,
      pagination: {
        page: 1,
        limit: 20,
        total: mockBranches.length,
        totalPages: 1
      }
    }
  });
});

// Create branch
app.post('/api/branches', (req, res) => {
  const newBranch = {
    id: Date.now().toString(),
    ...req.body,
    status: 'active'
  };
  res.json({
    success: true,
    data: newBranch,
    message: 'Branch created successfully'
  });
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'Mock API server is running',
    timestamp: new Date().toISOString()
  });
});

app.listen(PORT, () => {
  console.log(`🚀 Mock ARKPOS API server running on http://localhost:${PORT}`);
  console.log(`📊 Health check: http://localhost:${PORT}/api/health`);
  console.log(`🔐 Test login: POST http://localhost:${PORT}/api/auth/login`);
  console.log(`🌍 Frontend: http://localhost:3002`);
});