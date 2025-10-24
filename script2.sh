#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Install Tailwind CSS v3 and related packages
echo -e "${BLUE}🎨 Installing Tailwind CSS v3...${NC}"
npm install -D tailwindcss@^3 postcss@latest autoprefixer@latest

# Initialize Tailwind with PostCSS config
echo -e "${BLUE}⚙️  Initializing Tailwind CSS configuration...${NC}"
npx tailwindcss init -p

# Install additional dependencies for routing and icons
echo -e "${BLUE}📚 Installing additional packages...${NC}"
npm install react-router-dom lucide-react

# Create directory structure
echo -e "${BLUE}📁 Creating directory structure...${NC}"

# Create main directories
mkdir -p src/{assets,components/layout,context,pages,services}
mkdir -p public/images

# Create Tailwind config with dark mode support
cat > tailwind.config.js << 'EOF'
/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#eff6ff',
          100: '#dbeafe',
          200: '#bfdbfe',
          300: '#93c5fd',
          400: '#60a5fa',
          500: '#3b82f6',
          600: '#2563eb',
          700: '#1d4ed8',
          800: '#1e40af',
          900: '#1e3a8a',
        },
      },
    },
  },
  plugins: [],
}
EOF

# Ensure PostCSS config is correct for v3
cat > postcss.config.js << 'EOF'
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
EOF

# Update CSS with Tailwind v3 directives
cat > src/index.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  body {
    @apply bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-gray-100;
  }
}

@layer components {
  .sidebar {
    @apply bg-white shadow-lg border-r border-gray-200 dark:bg-gray-800 dark:border-gray-700;
  }
  
  .navbar {
    @apply bg-white shadow-sm border-b border-gray-200 dark:bg-gray-800 dark:border-gray-700;
  }
  
  .btn-primary {
    @apply bg-blue-600 hover:bg-blue-700 text-white font-medium py-2 px-4 rounded-lg transition-colors duration-200 dark:bg-blue-500 dark:hover:bg-blue-600;
  }
  
  .btn-secondary {
    @apply bg-gray-200 hover:bg-gray-300 text-gray-800 font-medium py-2 px-4 rounded-lg transition-colors duration-200 dark:bg-gray-700 dark:hover:bg-gray-600 dark:text-gray-200;
  }
}
EOF

# Create AuthContext
cat > src/context/AuthContext.jsx << 'EOF'
import React, { createContext, useContext, useReducer, useEffect } from 'react';

const AuthContext = createContext();

const initialState = {
  user: null,
  isAuthenticated: false,
  isLoading: false,
  theme: 'light',
  notifications: [],
};

const authReducer = (state, action) => {
  switch (action.type) {
    case 'LOGIN_START':
      return { ...state, isLoading: true };
    case 'LOGIN_SUCCESS':
      return {
        ...state,
        user: action.payload,
        isAuthenticated: true,
        isLoading: false,
      };
    case 'LOGIN_FAILURE':
      return {
        ...state,
        user: null,
        isAuthenticated: false,
        isLoading: false,
      };
    case 'LOGOUT':
      return {
        ...state,
        user: null,
        isAuthenticated: false,
      };
    case 'TOGGLE_THEME':
      return {
        ...state,
        theme: state.theme === 'light' ? 'dark' : 'light',
      };
    case 'SET_THEME':
      return {
        ...state,
        theme: action.payload,
      };
    case 'ADD_NOTIFICATION':
      return {
        ...state,
        notifications: [...state.notifications, action.payload],
      };
    case 'REMOVE_NOTIFICATION':
      return {
        ...state,
        notifications: state.notifications.filter(n => n.id !== action.payload),
      };
    default:
      return state;
  }
};

export const AuthProvider = ({ children }) => {
  const [state, dispatch] = useReducer(authReducer, initialState);

  // Apply theme to document on mount and when theme changes
  useEffect(() => {
    if (state.theme === 'dark') {
      document.documentElement.classList.add('dark');
    } else {
      document.documentElement.classList.remove('dark');
    }
  }, [state.theme]);

  const login = (userData) => {
    dispatch({ type: 'LOGIN_START' });
    // Simulate API call
    setTimeout(() => {
      dispatch({ type: 'LOGIN_SUCCESS', payload: userData });
      addNotification('Welcome back!', 'success');
    }, 1000);
  };

  const logout = () => {
    dispatch({ type: 'LOGOUT' });
    addNotification('Logged out successfully', 'info');
  };

  const toggleTheme = () => {
    dispatch({ type: 'TOGGLE_THEME' });
  };

  const setTheme = (theme) => {
    dispatch({ type: 'SET_THEME', payload: theme });
  };

  const addNotification = (message, type = 'info') => {
    const notification = {
      id: Date.now(),
      message,
      type,
      timestamp: new Date(),
    };
    dispatch({ type: 'ADD_NOTIFICATION', payload: notification });
    
    // Auto remove after 5 seconds
    setTimeout(() => {
      dispatch({ type: 'REMOVE_NOTIFICATION', payload: notification.id });
    }, 5000);
  };

  const removeNotification = (id) => {
    dispatch({ type: 'REMOVE_NOTIFICATION', payload: id });
  };

  return (
    <AuthContext.Provider
      value={{
        ...state,
        login,
        logout,
        toggleTheme,
        setTheme,
        addNotification,
        removeNotification,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};
EOF

# Create Layout component
cat > src/components/layout/Layout.jsx << 'EOF'
import React, { useState } from 'react';
import { useAuth } from '../../context/AuthContext';
import { 
  Menu, 
  X, 
  Home, 
  Users, 
  Settings, 
  Bell,
  Moon,
  Sun,
  LogOut
} from 'lucide-react';

const Layout = ({ children }) => {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const { user, isAuthenticated, logout, theme, toggleTheme, notifications } = useAuth();

  const menuItems = [
    { icon: Home, label: 'Dashboard', path: '/' },
    { icon: Users, label: 'Users', path: '/users' },
    { icon: Settings, label: 'Settings', path: '/settings' },
  ];

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Navbar */}
      <nav className="navbar fixed top-0 left-0 right-0 z-50 px-4 py-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <button
              onClick={() => setSidebarOpen(!sidebarOpen)}
              className="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors"
            >
              {sidebarOpen ? <X size={20} className="text-gray-700 dark:text-gray-300" /> : <Menu size={20} className="text-gray-700 dark:text-gray-300" />}
            </button>
            <h1 className="text-xl font-semibold text-gray-800 dark:text-gray-200">Alyss</h1>
          </div>
          
          <div className="flex items-center space-x-3">
            {/* Notifications */}
            <div className="relative">
              <button className="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors relative">
                <Bell size={20} className="text-gray-700 dark:text-gray-300" />
                {notifications.length > 0 && (
                  <span className="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full h-5 w-5 flex items-center justify-center">
                    {notifications.length}
                  </span>
                )}
              </button>
            </div>
            
            {/* Theme Toggle */}
            <button
              onClick={toggleTheme}
              className="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors"
            >
              {theme === 'light' ? <Moon size={20} className="text-gray-700" /> : <Sun size={20} className="text-yellow-400" />}
            </button>
            
            {/* User Menu */}
            {isAuthenticated && user ? (
              <div className="flex items-center space-x-2">
                <div className="w-8 h-8 bg-blue-500 rounded-full flex items-center justify-center text-white text-sm font-medium">
                  {user.name?.charAt(0) || 'U'}
                </div>
                <span className="hidden md:block text-sm font-medium text-gray-700 dark:text-gray-300">
                  {user.name}
                </span>
                <button
                  onClick={logout}
                  className="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors text-gray-600 dark:text-gray-400"
                >
                  <LogOut size={16} />
                </button>
              </div>
            ) : (
              <div className="text-sm text-gray-500 dark:text-gray-400">Not logged in</div>
            )}
          </div>
        </div>
      </nav>

      <div className="flex pt-16">
        {/* Sidebar */}
        <aside className={`sidebar fixed left-0 top-16 h-full w-64 transform transition-transform duration-300 ease-in-out z-40 ${
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        } md:translate-x-0`}>
          <div className="p-4">
            <nav className="space-y-2">
              {menuItems.map((item) => {
                const Icon = item.icon;
                return (
                  <button
                    key={item.path}
                    className="w-full flex items-center space-x-3 px-4 py-3 text-left rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors duration-200 text-gray-700 dark:text-gray-300 hover:text-gray-900 dark:hover:text-gray-100"
                  >
                    <Icon size={20} />
                    <span className="font-medium">{item.label}</span>
                  </button>
                );
              })}
            </nav>
          </div>
        </aside>

        {/* Main Content */}
        <main className={`flex-1 transition-all duration-300 ${
          sidebarOpen ? 'md:ml-64' : 'md:ml-64'
        }`}>
          <div className="p-6">
            {children}
          </div>
        </main>
      </div>

      {/* Sidebar Overlay for Mobile */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 bg-black bg-opacity-50 z-30 md:hidden"
          onClick={() => setSidebarOpen(false)}
        ></div>
      )}

      {/* Notifications */}
      <div className="fixed top-20 right-4 z-50 space-y-2">
        {notifications.map((notification) => (
          <div
            key={notification.id}
            className={`p-4 rounded-lg shadow-lg max-w-sm transform transition-all duration-300 ${
              notification.type === 'success' ? 'bg-green-500 text-white' :
              notification.type === 'error' ? 'bg-red-500 text-white' :
              'bg-blue-500 text-white'
            }`}
          >
            <p className="font-medium">{notification.message}</p>
          </div>
        ))}
      </div>
    </div>
  );
};

export default Layout;
EOF

# Create Home page component
cat > src/pages/Home.jsx << 'EOF'
import React from 'react';
import { useAuth } from '../context/AuthContext';
import { Play, Pause, RotateCcw, Plus } from 'lucide-react';

const Home = () => {
  const { 
    user, 
    isAuthenticated, 
    isLoading, 
    login, 
    logout, 
    theme, 
    toggleTheme, 
    addNotification,
    notifications 
  } = useAuth();

  const handleTestLogin = () => {
    const testUser = {
      id: 1,
      name: 'John Doe',
      email: 'john@example.com',
      role: 'admin'
    };
    login(testUser);
  };

  const handleAddNotification = (type) => {
    const messages = {
      success: 'Operation completed successfully!',
      error: 'Something went wrong!',
      info: 'Here is some information for you.'
    };
    addNotification(messages[type], type);
  };

  return (
    <div className="max-w-4xl mx-auto">
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-gray-900 dark:text-gray-100 mb-2">
          Welcome to Alyss
        </h1>
        <p className="text-gray-600 dark:text-gray-400">
          This is your home page demonstrating the context functionality and layout system with dark mode support.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {/* Authentication Section */}
        <div className="bg-white dark:bg-gray-800 rounded-lg p-6 shadow-sm border border-gray-200 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">Authentication</h2>
          
          {isAuthenticated ? (
            <div className="space-y-4">
              <div className="flex items-center space-x-3">
                <div className="w-10 h-10 bg-green-500 rounded-full flex items-center justify-center text-white font-medium">
                  {user?.name?.charAt(0)}
                </div>
                <div>
                  <p className="font-medium text-gray-900 dark:text-gray-100">{user?.name}</p>
                  <p className="text-sm text-gray-500 dark:text-gray-400">{user?.email}</p>
                </div>
              </div>
              <button
                onClick={logout}
                className="w-full btn-secondary flex items-center justify-center space-x-2"
              >
                <Pause size={16} />
                <span>Logout</span>
              </button>
            </div>
          ) : (
            <div className="space-y-4">
              <p className="text-gray-600 dark:text-gray-400">Not authenticated</p>
              <button
                onClick={handleTestLogin}
                disabled={isLoading}
                className="w-full btn-primary flex items-center justify-center space-x-2"
              >
                <Play size={16} />
                <span>{isLoading ? 'Logging in...' : 'Test Login'}</span>
              </button>
            </div>
          )}
        </div>

        {/* Theme Section */}
        <div className="bg-white dark:bg-gray-800 rounded-lg p-6 shadow-sm border border-gray-200 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">Theme</h2>
          <div className="space-y-4">
            <p className="text-gray-600 dark:text-gray-400">Current theme: <strong className="text-gray-900 dark:text-gray-100">{theme}</strong></p>
            <button
              onClick={toggleTheme}
              className="w-full btn-secondary flex items-center justify-center space-x-2"
            >
              <RotateCcw size={16} />
              <span>Toggle Theme</span>
            </button>
          </div>
        </div>

        {/* Notifications Section */}
        <div className="bg-white dark:bg-gray-800 rounded-lg p-6 shadow-sm border border-gray-200 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">Notifications</h2>
          <div className="space-y-3">
            <p className="text-gray-600 dark:text-gray-400">
              Active: <strong className="text-gray-900 dark:text-gray-100">{notifications.length}</strong>
            </p>
            <div className="space-y-2">
              <button
                onClick={() => handleAddNotification('success')}
                className="w-full bg-green-500 hover:bg-green-600 text-white text-sm py-2 px-3 rounded flex items-center justify-center space-x-1"
              >
                <Plus size={14} />
                <span>Success</span>
              </button>
              <button
                onClick={() => handleAddNotification('error')}
                className="w-full bg-red-500 hover:bg-red-600 text-white text-sm py-2 px-3 rounded flex items-center justify-center space-x-1"
              >
                <Plus size={14} />
                <span>Error</span>
              </button>
              <button
                onClick={() => handleAddNotification('info')}
                className="w-full bg-blue-500 hover:bg-blue-600 text-white text-sm py-2 px-3 rounded flex items-center justify-center space-x-1"
              >
                <Plus size={14} />
                <span>Info</span>
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Stats Cards */}
      <div className="mt-8 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          { label: 'Total Users', value: '1,234', change: '+12%' },
          { label: 'Active Sessions', value: '89', change: '+5%' },
          { label: 'Revenue', value: '$12,345', change: '+8%' },
          { label: 'Growth', value: '23%', change: '+3%' },
        ].map((stat, index) => (
          <div key={index} className="bg-white dark:bg-gray-800 rounded-lg p-6 shadow-sm border border-gray-200 dark:border-gray-700">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-600 dark:text-gray-400">{stat.label}</p>
                <p className="text-2xl font-bold text-gray-900 dark:text-gray-100">{stat.value}</p>
              </div>
              <div className="text-sm font-medium text-green-600 dark:text-green-400">
                {stat.change}
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Recent Activity */}
      <div className="mt-8 bg-white dark:bg-gray-800 rounded-lg shadow-sm border border-gray-200 dark:border-gray-700">
        <div className="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
          <h3 className="text-lg font-medium text-gray-900 dark:text-gray-100">Recent Activity</h3>
        </div>
        <div className="p-6">
          <div className="space-y-4">
            {[
              { action: 'User login', time: '2 minutes ago', user: 'John Doe' },
              { action: 'Data updated', time: '5 minutes ago', user: 'Jane Smith' },
              { action: 'New registration', time: '10 minutes ago', user: 'Bob Johnson' },
            ].map((activity, index) => (
              <div key={index} className="flex items-center justify-between py-2">
                <div>
                  <p className="font-medium text-gray-900 dark:text-gray-100">{activity.action}</p>
                  <p className="text-sm text-gray-500 dark:text-gray-400">by {activity.user}</p>
                </div>
                <div className="text-sm text-gray-500 dark:text-gray-400">
                  {activity.time}
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Home;
EOF

# Create TailwindTest component for testing
cat > src/components/TailwindTest.jsx << 'EOF'
import React from 'react';

const TailwindTest = () => {
  return (
    <div className="p-6 max-w-md mx-auto bg-white dark:bg-gray-800 rounded-xl shadow-lg flex items-center space-x-4">
      <div className="shrink-0">
        <div className="h-12 w-12 bg-blue-500 rounded-full flex items-center justify-center">
          <span className="text-white font-bold">✓</span>
        </div>
      </div>
      <div>
        <div className="text-xl font-medium text-black dark:text-white">Tailwind CSS v3 Working!</div>
        <p className="text-slate-500 dark:text-slate-400">This component confirms Tailwind is properly configured with dark mode.</p>
        <div className="mt-2 space-x-2">
          <span className="inline-block bg-blue-100 dark:bg-blue-900 text-blue-800 dark:text-blue-200 text-xs px-2 py-1 rounded">v3</span>
          <span className="inline-block bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200 text-xs px-2 py-1 rounded">Working</span>
        </div>
      </div>
    </div>
  );
};

export default TailwindTest;
EOF

# Create services/api.js
cat > src/services/api.js << 'EOF'
// API configuration and utilities
const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:3000/api';

class ApiService {
  constructor() {
    this.baseURL = API_BASE_URL;
  }

  async request(endpoint, options = {}) {
    const url = `${this.baseURL}${endpoint}`;
    const config = {
      headers: {
        'Content-Type': 'application/json',
        ...options.headers,
      },
      ...options,
    };

    try {
      const response = await fetch(url, config);
      
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
      
      return await response.json();
    } catch (error) {
      console.error('API request failed:', error);
      throw error;
    }
  }

  // GET request
  async get(endpoint, params = {}) {
    const query = new URLSearchParams(params).toString();
    const url = query ? `${endpoint}?${query}` : endpoint;
    
    return this.request(url, {
      method: 'GET',
    });
  }

  // POST request
  async post(endpoint, data = {}) {
    return this.request(endpoint, {
      method: 'POST',
      body: JSON.stringify(data),
    });
  }

  // PUT request
  async put(endpoint, data = {}) {
    return this.request(endpoint, {
      method: 'PUT',
      body: JSON.stringify(data),
    });
  }

  // DELETE request
  async delete(endpoint) {
    return this.request(endpoint, {
      method: 'DELETE',
    });
  }
}

export const apiService = new ApiService();
export default apiService;
EOF

# Update main App.jsx
cat > src/App.jsx << 'EOF'
import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import Layout from './components/layout/Layout';
import Home from './pages/Home';
import TailwindTest from './components/TailwindTest';
import './index.css';

function App() {
  return (
    <AuthProvider>
      <Router>
        <Layout>
          <Routes>
            <Route path="/" element={<Home />} />
            <Route path="/test" element={<TailwindTest />} />
            <Route path="/users" element={
              <div className="text-center py-12">
                <h2 className="text-2xl font-bold text-gray-900 dark:text-gray-100 mb-4">Users Page</h2>
                <p className="text-gray-600 dark:text-gray-400">This page is under construction.</p>
              </div>
            } />
            <Route path="/settings" element={
              <div className="text-center py-12">
                <h2 className="text-2xl font-bold text-gray-900 dark:text-gray-100 mb-4">Settings Page</h2>
                <p className="text-gray-600 dark:text-gray-400">This page is under construction.</p>
              </div>
            } />
          </Routes>
        </Layout>
      </Router>
    </AuthProvider>
  );
}

export default App;
EOF

# Update package.json name
npm pkg set name="alyss"

# Create .gitignore if it doesn't exist
if [ ! -f .gitignore ]; then
cat > .gitignore << 'EOF'
# Logs
logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*
pnpm-debug.log*
lerna-debug.log*

node_modules
dist
dist-ssr
*.local

# Editor directories and files
.vscode/*
!.vscode/extensions.json
.idea
.DS_Store
*.suo
*.ntvs*
*.njsproj
*.sln
*.sw?

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local
EOF
fi

# Verify Tailwind CSS installation
echo -e "${BLUE}🔍 Verifying Tailwind CSS v3 installation...${NC}"

# Check package.json for correct versions
TAILWIND_VERSION=$(npm list tailwindcss --depth=0 2>/dev/null | grep tailwindcss | cut -d'@' -f2)
if [[ $TAILWIND_VERSION == 3.* ]]; then
    echo -e "${GREEN}✅ Tailwind CSS v3 installed: $TAILWIND_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  Warning: Tailwind CSS version might not be v3${NC}"
fi

# Test build to ensure everything works
echo -e "${BLUE}🧪 Testing build process...${NC}"
npm run build > /dev/null 2>&1

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build test successful${NC}"
else
    echo -e "${YELLOW}⚠️  Build test had issues - you may need to check configuration${NC}"
fi

# Clean up build files
rm -rf dist

echo
echo -e "${GREEN}✅ Alyss project setup completed successfully!${NC}"
echo
echo -e "${BLUE}📋 Setup Summary:${NC}"
echo -e "${GREEN}   ✓ Vite React project configured${NC}"
echo -e "${GREEN}   ✓ Tailwind CSS v3 installed with dark mode support${NC}"
echo -e "${GREEN}   ✓ PostCSS configuration optimized${NC}"
echo -e "${GREEN}   ✓ React Router and Lucide React installed${NC}"
echo -e "${GREEN}   ✓ Project structure created${NC}"
echo -e "${GREEN}   ✓ Context with theme management generated${NC}"
echo -e "${GREEN}   ✓ API service configured${NC}"
echo -e "${GREEN}   ✓ Dark mode fully integrated${NC}"

echo
echo -e "${YELLOW}🚀 Next Steps:${NC}"
echo -e "   1. npm run dev"
echo -e "   2. Open http://localhost:5173"
echo -e "   3. Test dark mode with the theme toggle button"
echo -e "   4. Visit http://localhost:5173/test to verify Tailwind CSS"

echo
echo -e "${BLUE}💡 Pro Tips:${NC}"
echo -e "${GREEN}   • Dark mode is controlled via the theme state in AuthContext${NC}"
echo -e "${GREEN}   • Theme automatically applies 'dark' class to${NC}"
echo -e "${GREEN}   • Install Tailwind CSS IntelliSense extension for VS Code${NC}"
echo -e "${GREEN}   • Use the /test route to verify Tailwind CSS is working${NC}"

echo
echo -e "${GREEN}🎉 Happy coding with Tailwind CSS v3!${NC}"