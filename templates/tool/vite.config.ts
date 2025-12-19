// ================================
// Vite 配置模板
// 适用于：Vue 3 + TypeScript 项目
// 位置：项目根目录 vite.config.ts
// ================================

import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import path from 'path'

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  // 加载环境变量
  const env = loadEnv(mode, process.cwd())

  return {
    // 插件配置
    plugins: [
      vue()
    ],

    // 路径别名
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
        '@components': path.resolve(__dirname, './src/components'),
        '@views': path.resolve(__dirname, './src/views'),
        '@utils': path.resolve(__dirname, './src/utils'),
        '@assets': path.resolve(__dirname, './src/assets')
      }
    },

    // 开发服务器配置
    server: {
      port: 5173,           // 开发服务器端口
      host: true,           // 监听所有地址（支持局域网访问）
      open: true,           // 自动打开浏览器
      cors: true,           // 允许跨域

      // 代理配置
      proxy: {
        '/api': {
          target: env.VITE_API_BASE_URL || 'http://localhost:3000',
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/api/, '')
        }
      },

      // 热更新配置
      hmr: {
        overlay: true
      },

      // 监听配置（Docker/WSL 需要）
      watch: {
        usePolling: false  // 设为 true 在 Docker 中使用
      }
    },

    // 构建配置
    build: {
      outDir: 'dist',       // 输出目录
      assetsDir: 'assets',  // 静态资源目录
      sourcemap: mode === 'development',  // 开发环境生成 sourcemap
      minify: mode === 'production' ? 'esbuild' : false,  // 生产环境压缩

      // Rollup 打包配置
      rollupOptions: {
        output: {
          // 代码分割
          manualChunks: {
            'vue-vendor': ['vue', 'vue-router', 'pinia'],
            'utils': ['axios', 'lodash-es']
          },
          // 文件命名
          chunkFileNames: 'js/[name]-[hash].js',
          entryFileNames: 'js/[name]-[hash].js',
          assetFileNames: '[ext]/[name]-[hash].[ext]'
        },
        // Tree-shaking 优化
        treeshake: {
          moduleSideEffects: false
        }
      },

      // 大文件警告阈值（KB）
      chunkSizeWarningLimit: 1000,

      // CSS 代码分割
      cssCodeSplit: true
    },

    // CSS 配置
    css: {
      preprocessorOptions: {
        scss: {
          // SCSS 全局变量
          additionalData: `@import "@/styles/variables.scss";`
        }
      },
      // CSS 压缩
      minify: mode === 'production'
    },

    // 定义全局常量
    define: {
      __APP_TITLE__: JSON.stringify(env.VITE_APP_TITLE),
      __API_BASE_URL__: JSON.stringify(env.VITE_API_BASE_URL)
    },

    // 优化配置
    optimizeDeps: {
      include: ['vue', 'vue-router', 'pinia'],
      exclude: []
    }
  }
})
