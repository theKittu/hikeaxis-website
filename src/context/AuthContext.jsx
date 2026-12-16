import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [session, setSession] = useState(null);
  const [user, setUser] = useState(null);
  const [profile, setProfile] = useState(null);
  const [roles, setRoles] = useState([]);
  const [loading, setLoading] = useState(true);

  const loadUserDetails = useCallback(async (authUser) => {
    if (!authUser || !supabase) {
      setProfile(null);
      setRoles([]);
      return { profile: null, roles: [] };
    }

    const [profileRes, rolesRes] = await Promise.all([
      supabase.from('profiles').select('*').eq('id', authUser.id).maybeSingle(),
      supabase.from('user_roles').select('role').eq('user_id', authUser.id),
    ]);

    const userProfile = profileRes.data || null;
    const tableRoles = (rolesRes.data || []).map((r) => r.role).filter(Boolean);
    const profileRole = userProfile?.role ? [userProfile.role] : [];
    const userRoles = Array.from(new Set([...profileRole, ...tableRoles]));

    setProfile(userProfile);
    setRoles(userRoles);
    return { profile: userProfile, roles: userRoles };
  }, []);

  useEffect(() => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      return;
    }

    let isMounted = true;

    supabase.auth.getSession().then(async ({ data: { session: currentSession } }) => {
      if (!isMounted) return;
      setSession(currentSession);
      const currentUser = currentSession?.user || null;
      setUser(currentUser);
      if (currentUser) {
        await loadUserDetails(currentUser);
      }
      if (isMounted) setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange(async (_event, newSession) => {
      if (!isMounted) return;
      setSession(newSession);
      const newUser = newSession?.user || null;
      setUser(newUser);
      if (newUser) {
        await loadUserDetails(newUser);
      } else {
        setProfile(null);
        setRoles([]);
      }
      if (isMounted) setLoading(false);
    });

    return () => {
      isMounted = false;
      subscription.unsubscribe();
    };
  }, [loadUserDetails]);

  const getPrimaryDashboardPath = useCallback(
    (roleList = roles) => {
      if (roleList.includes('admin')) return '/admin';
      if (roleList.includes('trainer')) return '/trainer';
      return '/student';
    },
    [roles]
  );

  const signUpStudent = async ({ fullName, email, phone, password }) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }

    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: {
          full_name: fullName,
          phone,
        },
        emailRedirectTo: window.location.origin + '/login',
      },
    });

    return { data, error };
  };

  const signIn = async ({ email, password }) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }

    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    if (error) {
      return { data, error };
    }

    const details = await loadUserDetails(data.user);
    return { data, error: null, ...details };
  };

  const signOut = async () => {
    if (!supabase) return;
    await supabase.auth.signOut();
    setSession(null);
    setUser(null);
    setProfile(null);
    setRoles([]);
  };

  const requestPasswordReset = async (email) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.resetPasswordForEmail(email, {
      redirectTo: window.location.origin + '/reset-password',
    });
  };

  const updatePassword = async (newPassword) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.updateUser({ password: newPassword });
  };

  const resendVerificationEmail = async (email) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.resend({
      type: 'signup',
      email,
      options: {
        emailRedirectTo: window.location.origin + '/login',
      },
    });
  };

  const value = {
    session,
    user,
    profile,
    roles,
    loading,
    isAdmin: roles.includes('admin'),
    isTrainer: roles.includes('trainer'),
    isStudent: roles.includes('student'),
    getPrimaryDashboardPath,
    refreshProfile: () => loadUserDetails(user),
    signUpStudent,
    signIn,
    signOut,
    requestPasswordReset,
    updatePassword,
    resendVerificationEmail,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used inside AuthProvider');
  }
  return ctx;
}
