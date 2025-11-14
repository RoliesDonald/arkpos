/// Authentication & Authorization Service Contract
/// Defines the interface for user authentication, RBAC permissions, and multi-store access control
/// Implements ARKPOS Constitution Principle II (Data Security & Access Control)

import 'package:arkpos/models/user.dart';
import 'package:arkpos/core/result.dart';

/// Abstract interface for authentication service
abstract class AuthService {
  /// Authenticate user with credentials
  Future<Result<AuthResult>> authenticate({
    required String username,
    required String password,
    String? branchId,
    bool rememberMe = false,
  });

  /// Authenticate with biometric
  Future<Result<AuthResult>> authenticateWithBiometric({
    required String userId,
    BiometricType biometricType,
  });

  /// Refresh authentication token
  Future<Result<AuthToken>> refreshToken(String refreshToken);

  /// Logout user
  Future<Result<void>> logout();

  /// Get current authenticated user
  Future<Result<User>> getCurrentUser();

  /// Update user profile
  Future<Result<User>> updateProfile({
    required String userId,
    Map<String, dynamic> updates,
  });

  /// Change password
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Enable biometric authentication
  Future<Result<void>> enableBiometric({
    required BiometricType biometricType,
  });

  /// Disable biometric authentication
  Future<Result<void>> disableBiometric();

  /// Validate session
  Future<bool> validateSession();

  /// Get user permissions
  Future<List<Permission>> getUserPermissions(String userId);

  /// Check specific permission
  Future<bool> hasPermission({
    required String userId,
    required Permission permission,
    String? branchId,
    String? context,
  });

  /// Check role membership
  Future<bool> hasRole({
    required String userId,
    required String role,
    String? branchId,
  });

  /// Get user roles
  Future<List<Role>> getUserRoles({
    required String userId,
    String? branchId,
  });
}

/// Repository for authentication data
abstract class AuthRepository {
  /// Save user session
  Future<void> saveSession(AuthSession session);

  /// Get current session
  Future<AuthSession?> getCurrentSession();

  /// Update session
  Future<void> updateSession(AuthSession session);

  /// Delete session
  Future<void> deleteSession(String sessionId);

  /// Save user credentials securely
  Future<void> saveCredentials(UserCredentials credentials);

  /// Get stored credentials
  Future<UserCredentials?> getCredentials(String username);

  /// Delete stored credentials
  Future<void> deleteCredentials(String username);

  /// Save biometric data
  Future<void> saveBiometricData(BiometricData biometricData);

  /// Get biometric data
  Future<BiometricData?> getBiometricData(String userId);

  /// Delete biometric data
  Future<void> deleteBiometricData(String userId);

  /// Save user permissions cache
  Future<void> cachePermissions({
    required String userId,
    required List<Permission> permissions,
    DateTime? expiresAt,
  });

  /// Get cached permissions
  Future<List<Permission>?> getCachedPermissions(String userId);

  /// Invalidate permissions cache
  Future<void> invalidatePermissionsCache(String userId);
}

/// Authorization service for RBAC
abstract class AuthorizationService {
  /// Check if user can perform action on resource
  Future<bool> canPerformAction({
    required String userId,
    required String action,
    required String resource,
    String? resourceId,
    String? branchId,
    Map<String, dynamic>? context,
  });

  /// Get user permissions for branch
  Future<List<Permission>> getBranchPermissions({
    required String userId,
    required String branchId,
  });

  /// Check branch access
  Future<bool> hasBranchAccess({
    required String userId,
    required String branchId,
    PermissionLevel level = PermissionLevel.read,
  });

  /// Get accessible branches for user
  Future<List<Branch>> getAccessibleBranches(String userId);

  /// Assign role to user
  Future<Result<void>> assignRole({
    required String userId,
    required String roleId,
    String? branchId,
    DateTime? expiresAt,
  });

  /// Remove role from user
  Future<Result<void>> removeRole({
    required String userId,
    required String roleId,
    String? branchId,
  });

  /// Grant permission to user
  Future<Result<void>> grantPermission({
    required String userId,
    required Permission permission,
    String? branchId,
    String? resourceId,
    DateTime? expiresAt,
  });

  /// Revoke permission from user
  Future<Result<void>> revokePermission({
    required String userId,
    required Permission permission,
    String? branchId,
    String? resourceId,
  });

  /// Create custom role
  Future<Result<Role>> createRole({
    required String name,
    required String description,
    required List<Permission> permissions,
    String? branchId,
  });

  /// Update role
  Future<Result<Role>> updateRole({
    required String roleId,
    Map<String, dynamic> updates,
  });

  /// Delete role
  Future<Result<void>> deleteRole(String roleId);

  /// Get all roles
  Future<List<Role>> getAllRoles({String? branchId});

  /// Get role by ID
  Future<Role?> getRole(String roleId);

  /// Check permission inheritance
  Future<List<Permission>> getEffectivePermissions({
    required String userId,
    String? branchId,
    String? resourceId,
  });

  /// Evaluate policy rules
  Future<PolicyEvaluationResult> evaluatePolicy({
    required Policy policy,
    required Map<String, dynamic> context,
    String? userId,
    String? branchId,
  });
}

/// Token management service
abstract class TokenService {
  /// Generate access token
  Future<String> generateAccessToken({
    required String userId,
    required List<String> permissions,
    String? branchId,
    Duration? expiresIn,
  });

  /// Generate refresh token
  Future<String> generateRefreshToken({
    required String userId,
    Duration? expiresIn,
  });

  /// Validate access token
  Future<TokenValidationResult> validateAccessToken(String token);

  /// Validate refresh token
  Future<TokenValidationResult> validateRefreshToken(String token);

  /// Revoke token
  Future<void> revokeToken(String token);

  /// Revoke all user tokens
  Future<void> revokeAllUserTokens(String userId);

  /// Refresh access token
  Future<String> refreshAccessToken(String refreshToken);

  /// Get token claims
  Future<TokenClaims?> getTokenClaims(String token);

  /// Check if token is expired
  bool isTokenExpired(String token);

  /// Get token expiration time
  DateTime? getTokenExpiration(String token);
}

/// Session management service
abstract class SessionService {
  /// Create new session
  Future<AuthSession> createSession({
    required String userId,
    required String deviceId,
    String? branchId,
    Map<String, dynamic>? metadata,
    Duration? timeout,
  });

  /// Get session by ID
  Future<AuthSession?> getSession(String sessionId);

  /// Update session activity
  Future<void> updateSessionActivity(String sessionId);

  /// Extend session
  Future<void> extendSession(String sessionId, Duration extension);

  /// Terminate session
  Future<void> terminateSession(String sessionId);

  /// Terminate all user sessions
  Future<void> terminateAllUserSessions(String userId);

  /// Terminate expired sessions
  Future<void> terminateExpiredSessions();

  /// Get active sessions for user
  Future<List<AuthSession>> getUserSessions(String userId);

  /// Get all active sessions
  Future<List<AuthSession>> getAllActiveSessions();

  /// Validate session
  Future<bool> validateSession(String sessionId);

  /// Check session timeout
  Future<bool> isSessionExpired(String sessionId);

  /// Get session statistics
  Future<SessionStatistics> getSessionStatistics();
}

/// Security service for enhanced security features
abstract class SecurityService {
  /// Enable two-factor authentication
  Future<Result<void>> enableTwoFactorAuth(String userId);

  /// Disable two-factor authentication
  Future<Result<void>> disableTwoFactorAuth(String userId);

  /// Verify two-factor authentication
  Future<Result<bool>> verifyTwoFactorAuth({
    required String userId,
    required String code,
  });

  /// Generate backup codes
  Future<Result<List<String>>> generateBackupCodes(String userId);

  /// Verify backup code
  Future<Result<bool>> verifyBackupCode({
    required String userId,
    required String code,
  });

  /// Lock user account
  Future<Result<void>> lockAccount({
    required String userId,
    required String reason,
    Duration? lockDuration,
    String? lockedBy,
  });

  /// Unlock user account
  Future<Result<void>> unlockAccount({
    required String userId,
    String? unlockedBy,
  });

  /// Check if account is locked
  Future<bool> isAccountLocked(String userId);

  /// Reset user password
  Future<Result<void>> resetPassword({
    required String userId,
    required String newPassword,
    required String resetToken,
  });

  /// Generate password reset token
  Future<Result<String>> generatePasswordResetToken(String userId);

  /// Check password strength
  Future<PasswordStrengthResult> checkPasswordStrength(String password);

  /// Detect suspicious activity
  Future<List<SuspiciousActivity>> detectSuspiciousActivity({
    required String userId,
    Duration timeWindow = const Duration(hours: 24),
  });

  /// Report security incident
  Future<Result<void>> reportSecurityIncident({
    required SecurityIncident incident,
  });

  /// Get security audit logs
  Future<List<SecurityAuditLog>> getSecurityAuditLogs({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    SecurityEventType? eventType,
    int limit = 100,
  });
}

/// Multi-tenant/Branch access control service
abstract class BranchAccessService {
  /// Get branch access level for user
  Future<BranchAccessLevel> getBranchAccessLevel({
    required String userId,
    required String branchId,
  });

  /// Grant branch access to user
  Future<Result<void>> grantBranchAccess({
    required String userId,
    required String branchId,
    required BranchAccessLevel accessLevel,
    DateTime? expiresAt,
    String? grantedBy,
  });

  /// Revoke branch access from user
  Future<Result<void>> revokeBranchAccess({
    required String userId,
    required String branchId,
    String? revokedBy,
  });

  /// Update branch access level
  Future<Result<void>> updateBranchAccessLevel({
    required String userId,
    required String branchId,
    required BranchAccessLevel newAccessLevel,
    String? updatedBy,
  });

  /// Get all accessible branches for user
  Future<List<BranchAccess>> getUserBranchAccess(String userId);

  /// Get users with access to branch
  Future<List<User>> getBranchUsers(String branchId);

  /// Check if user has specific branch permission
  Future<bool> hasBranchPermission({
    required String userId,
    required String branchId,
    required BranchPermission permission,
  });

  /// Get branch permissions for user
  Future<List<BranchPermission>> getBranchPermissions({
    required String userId,
    required String branchId,
  });

  /// Create branch-specific role
  Future<Result<Role>> createBranchRole({
    required String branchId,
    required String name,
    required String description,
    required List<BranchPermission> permissions,
  });

  /// Assign branch role to user
  Future<Result<void>> assignBranchRole({
    required String userId,
    required String branchId,
    required String roleId,
  });

  /// Validate branch access for operation
  Future<bool> validateBranchAccess({
    required String userId,
    required String branchId,
    required String operation,
    String? resourceId,
  });

  /// Get branch access hierarchy
  Future<List<Branch>> getBranchHierarchy(String branchId);

  /// Check inherited permissions
  Future<List<BranchPermission>> getInheritedPermissions({
    required String userId,
    required String branchId,
  });
}

/// Enums for authentication and authorization
enum AuthResultType {
  success,
  invalidCredentials,
  accountLocked,
  accountDisabled,
  passwordExpired,
  twoFactorRequired,
  branchAccessDenied,
  networkError,
  serverError,
}

enum BiometricType {
  fingerprint,
  face,
  voice,
  iris,
  palm,
}

enum PermissionLevel {
  none,
  read,
  write,
  delete,
  admin,
}

enum TokenType {
  access,
  refresh,
  reset,
  emailVerification,
  twoFactor,
}

enum SessionStatus {
  active,
  inactive,
  expired,
  terminated,
  suspended,
}

enum SecurityEventType {
  login,
  logout,
  passwordChange,
  roleAssignment,
  permissionChange,
  accountLock,
  accountUnlock,
  suspiciousActivity,
  dataAccess,
  configurationChange,
}

enum BranchAccessLevel {
  none,
  view,
  transact,
  manage,
  admin,
  owner,
}

enum BranchPermission {
  viewSales,
  processSales,
  processReturns,
  manageInventory,
  viewReports,
  manageUsers,
  manageSettings,
  exportData,
  approveTransactions,
  overrideLimits,
  viewAuditLogs,
}

enum PasswordStrengthLevel {
  veryWeak,
  weak,
  fair,
  good,
  strong,
}

/// Value objects and models
class AuthResult {
  final AuthResultType resultType;
  final User? user;
  final AuthToken? token;
  final String? message;
  final String? errorCode;
  final bool requiresTwoFactor;
  final List<String> availableBranches;
  final Map<String, dynamic>? metadata;

  const AuthResult({
    required this.resultType,
    this.user,
    this.token,
    this.message,
    this.errorCode,
    this.requiresTwoFactor = false,
    this.availableBranches = const [],
    this.metadata,
  });
}

class AuthToken {
  final String accessToken;
  final String refreshToken;
  final TokenType tokenType;
  final DateTime expiresAt;
  final DateTime refreshExpiresAt;
  final String scope;
  final Map<String, dynamic>? claims;

  const AuthToken({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresAt,
    required this.refreshExpiresAt,
    required this.scope,
    this.claims,
  });
}

class AuthSession {
  final String sessionId;
  final String userId;
  final String deviceId;
  final String? branchId;
  final SessionStatus status;
  final DateTime createdAt;
  final DateTime lastActivityAt;
  final DateTime expiresAt;
  final String? ipAddress;
  final String? userAgent;
  final Map<String, dynamic>? metadata;

  const AuthSession({
    required this.sessionId,
    required this.userId,
    required this.deviceId,
    this.branchId,
    required this.status,
    required this.createdAt,
    required this.lastActivityAt,
    required this.expiresAt,
    this.ipAddress,
    this.userAgent,
    this.metadata,
  });
}

class Permission {
  final String id;
  final String name;
  final String description;
  final String resource;
  final String action;
  final String? condition;
  final Map<String, dynamic>? parameters;

  const Permission({
    required this.id,
    required this.name,
    required this.description,
    required this.resource,
    required this.action,
    this.condition,
    this.parameters,
  });

  /// Create permission from string format "resource:action"
  factory Permission.fromString(String permissionString) {
    final parts = permissionString.split(':');
    if (parts.length != 2) {
      throw ArgumentError('Invalid permission format: $permissionString');
    }
    return Permission(
      id: permissionString,
      name: permissionString,
      description: permissionString,
      resource: parts[0],
      action: parts[1],
    );
  }

  /// Convert to string format
  String toString() => '$resource:$action';
}

class Role {
  final String id;
  final String name;
  final String description;
  final List<Permission> permissions;
  final bool isSystem;
  final bool isActive;
  final String? branchId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Role({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
    this.isSystem = false,
    this.isActive = true,
    this.branchId,
    required this.createdAt,
    required this.updatedAt,
  });
}

class BranchAccess {
  final String userId;
  final String branchId;
  final BranchAccessLevel accessLevel;
  final List<BranchPermission> permissions;
  final DateTime grantedAt;
  final DateTime? expiresAt;
  final String? grantedBy;

  const BranchAccess({
    required this.userId,
    required this.branchId,
    required this.accessLevel,
    required this.permissions,
    required this.grantedAt,
    this.expiresAt,
    this.grantedBy,
  });
}

class TokenValidationResult {
  final bool isValid;
  final String? userId;
  final List<String>? permissions;
  final String? branchId;
  final DateTime? expiresAt;
  final String? error;
  final TokenValidationErrorCode? errorCode;

  const TokenValidationResult({
    required this.isValid,
    this.userId,
    this.permissions,
    this.branchId,
    this.expiresAt,
    this.error,
    this.errorCode,
  });
}

class TokenClaims {
  final String userId;
  final String username;
  final List<String> roles;
  final List<String> permissions;
  final String? branchId;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String? sessionId;
  final Map<String, dynamic>? customClaims;

  const TokenClaims({
    required this.userId,
    required this.username,
    required this.roles,
    required this.permissions,
    this.branchId,
    required this.issuedAt,
    required this.expiresAt,
    this.sessionId,
    this.customClaims,
  });
}

class Policy {
  final String id;
  final String name;
  final String description;
  final List<PolicyRule> rules;
  final bool isActive;
  final int priority;

  const Policy({
    required this.id,
    required this.name,
    required this.description,
    required this.rules,
    this.isActive = true,
    this.priority = 0,
  });
}

class PolicyRule {
  final String condition;
  final String effect; // allow or deny
  final Map<String, dynamic> parameters;

  const PolicyRule({
    required this.condition,
    required this.effect,
    required this.parameters,
  });
}

class PolicyEvaluationResult {
  final bool isAllowed;
  final String reason;
  final List<String> matchedRules;
  final Map<String, dynamic>? evaluationContext;

  const PolicyEvaluationResult({
    required this.isAllowed,
    required this.reason,
    required this.matchedRules,
    this.evaluationContext,
  });
}

/// Security-related models
class UserCredentials {
  final String username;
  final String hashedPassword;
  final String salt;
  final DateTime lastChanged;
  final int failedAttempts;
  final DateTime? lockedUntil;

  const UserCredentials({
    required this.username,
    required this.hashedPassword,
    required this.salt,
    required this.lastChanged,
    this.failedAttempts = 0,
    this.lockedUntil,
  });
}

class BiometricData {
  final String userId;
  final BiometricType type;
  final String templateHash;
  final DateTime createdAt;
  final DateTime lastUsed;
  final bool isActive;

  const BiometricData({
    required this.userId,
    required this.type,
    required this.templateHash,
    required this.createdAt,
    required this.lastUsed,
    this.isActive = true,
  });
}

class PasswordStrengthResult {
  final PasswordStrengthLevel strengthLevel;
  final int score;
  final List<String> suggestions;
  final List<String> weaknesses;

  const PasswordStrengthResult({
    required this.strengthLevel,
    required this.score,
    required this.suggestions,
    required this.weaknesses,
  });
}

class SuspiciousActivity {
  final String id;
  final String userId;
  final SecurityEventType eventType;
  final String description;
  final String ipAddress;
  final String? userAgent;
  final DateTime timestamp;
  final Map<String, dynamic> context;
  final bool isResolved;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  const SuspiciousActivity({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.description,
    required this.ipAddress,
    this.userAgent,
    required this.timestamp,
    required this.context,
    this.isResolved = false,
    this.resolvedAt,
    this.resolvedBy,
  });
}

class SecurityIncident {
  final String id;
  final SecurityIncidentType type;
  final String description;
  final String? userId;
  final String? branchId;
  final SeverityLevel severity;
  final DateTime timestamp;
  final Map<String, dynamic> details;
  final bool isInvestigated;
  final DateTime? investigatedAt;
  final String? investigatedBy;

  const SecurityIncident({
    required this.id,
    required this.type,
    required this.description,
    this.userId,
    this.branchId,
    required this.severity,
    required this.timestamp,
    required this.details,
    this.isInvestigated = false,
    this.investigatedAt,
    this.investigatedBy,
  });
}

class SecurityAuditLog {
  final String id;
  final String userId;
  final SecurityEventType eventType;
  final String description;
  final String? branchId;
  final String? resourceId;
  final String? ipAddress;
  final String? userAgent;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;
  final bool isSuccess;

  const SecurityAuditLog({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.description,
    this.branchId,
    this.resourceId,
    this.ipAddress,
    this.userAgent,
    required this.timestamp,
    this.metadata,
    this.isSuccess = true,
  });
}

class SessionStatistics {
  final int totalSessions;
  final int activeSessions;
  final int expiredSessions;
  final int terminatedSessions;
  final double averageSessionDuration;
  final DateTime? peakActivityTime;
  final Map<String, int> sessionsByDeviceType;
  final Map<String, int> sessionsByBranch;

  const SessionStatistics({
    required this.totalSessions,
    required this.activeSessions,
    required this.expiredSessions,
    required this.terminatedSessions,
    required this.averageSessionDuration,
    this.peakActivityTime,
    required this.sessionsByDeviceType,
    required this.sessionsByBranch,
  });
}

/// Additional enums for security
enum SecurityIncidentType {
  unauthorizedAccess,
  dataBreach,
  malwareDetection,
  phishingAttempt,
  accountTakeover,
  privilegeEscalation,
  dataExfiltration,
  systemCompromise,
}

enum SeverityLevel {
  low,
  medium,
  high,
  critical,
}

enum TokenValidationErrorCode {
  expired,
  invalid,
  malformed,
  revoked,
  insufficientScope,
  invalidSignature,
}