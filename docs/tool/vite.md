# Vite 构建工具配置

## 📌 适用场景

Vite 是新一代前端构建工具，提供极速的开发体验。适用于：

- Vue 3、React、Svelte 等现代前端框架
- TypeScript 项目
- 需要快速热更新（HMR）的开发环境
- 生产环境优化构建

---

## 🎯 Vite 特性

| 特性 | 说明 |
|------|------|
| **⚡ 极速启动** | 利用浏览器原生 ESM，无需打包即可启动 |
| **🔥 热更新** | 基于 ESM 的 HMR，更新速度不受项目大小影响 |
| **📦 优化构建** | 使用 Rollup 打包，自动代码分割和优化 |
| **🔌 插件生态** | 兼容 Rollup 插件，丰富的社区插件 |
| **🛠 TypeScript** | 开箱即用的 TypeScript 支持 |

---

## 1️⃣ 基础配置

### Vue 3 + TypeScript 配置

```typescript
// ================================
// vite.config.ts
// Vue 3 + TypeScript 项目配置
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import path from 'path'

// https://vitejs.dev/config/
export default defineConfig({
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
    proxy: {
      // 代理 API 请求
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api/, '')
      }
    }
  },

  // 构建配置
  build: {
    outDir: 'dist',       // 输出目录
    assetsDir: 'assets',  // 静态资源目录
    sourcemap: false,     // 不生成 sourcemap（生产环境）
    minify: 'esbuild',    // 压缩方式：esbuild（快） / terser（更小）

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
      }
    },

    // 大文件警告阈值（KB）
    chunkSizeWarningLimit: 1000
  },

  // CSS 配置
  css: {
    preprocessorOptions: {
      scss: {
        // SCSS 全局变量
        additionalData: `@import "@/styles/variables.scss";`
      }
    }
  }
})
```

---

## 2️⃣ 响应式配置（环境变量）

### 环境变量文件

```bash
# .env.development（开发环境）
VITE_APP_TITLE=My App (Dev)
VITE_API_BASE_URL=http://localhost:3000/api
VITE_ENABLE_MOCK=true

# .env.production（生产环境）
VITE_APP_TITLE=My App
VITE_API_BASE_URL=https://api.example.com
VITE_ENABLE_MOCK=false
```

### 响应式配置

```typescript
// ================================
// vite.config.ts（响应式配置）
// 根据环境自动切换配置
// ================================

import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import path from 'path'

export default defineConfig(({ mode }) => {
  // 加载环境变量
  const env = loadEnv(mode, process.cwd())

  return {
    plugins: [vue()],

    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src')
      }
    },

    server: {
      port: 5173,
      proxy: env.VITE_ENABLE_MOCK === 'true' ? undefined : {
        '/api': {
          target: env.VITE_API_BASE_URL,
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/api/, '')
        }
      }
    },

    build: {
      // 生产环境开启压缩
      minify: mode === 'production' ? 'esbuild' : false,
      // 开发环境生成 sourcemap
      sourcemap: mode === 'development'
    },

    // 定义全局常量
    define: {
      __APP_TITLE__: JSON.stringify(env.VITE_APP_TITLE),
      __API_BASE_URL__: JSON.stringify(env.VITE_API_BASE_URL)
    }
  }
})
```

---

## 3️⃣ 实验性功能配置

### Rolldown 打包器（实验性）

Rolldown 是 Vite 团队开发的下一代打包器，比 Rollup 更快。

```typescript
// ================================
// vite.config.ts（Rolldown 配置）
// 实验性功能，谨慎使用
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],

  // 实验性功能
  experimental: {
    // 使用 Rolldown 替代 Rollup（需安装 @rolldown/vite-plugin）
    // 注意：截至 2025 年 12 月，Rolldown 仍在开发中
    // rolldown: true
  },

  build: {
    // 使用 SWC 压缩（比 esbuild 更快）
    minify: 'esbuild',  // 可选：'esbuild' | 'terser' | false

    // 启用 CSS 代码分割
    cssCodeSplit: true,

    // 启用模块预加载
    modulePreload: {
      polyfill: true
    }
  }
})
```

---

## 4️⃣ 常用插件配置

### 自动导入插件

```typescript
// ================================
// vite.config.ts（自动导入配置）
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import AutoImport from 'unplugin-auto-import/vite'
import Components from 'unplugin-vue-components/vite'
import { ElementPlusResolver } from 'unplugin-vue-components/resolvers'

export default defineConfig({
  plugins: [
    vue(),

    // 自动导入 Vue API
    AutoImport({
      imports: ['vue', 'vue-router', 'pinia'],
      dts: 'src/auto-imports.d.ts',
      resolvers: [ElementPlusResolver()]
    }),

    // 自动导入组件
    Components({
      dts: 'src/components.d.ts',
      resolvers: [ElementPlusResolver()]
    })
  ]
})
```

### 安装依赖

```bash
npm install -D unplugin-auto-import unplugin-vue-components
```

---

### SVG 图标插件

```typescript
// ================================
// vite.config.ts（SVG 图标配置）
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { createSvgIconsPlugin } from 'vite-plugin-svg-icons'
import path from 'path'

export default defineConfig({
  plugins: [
    vue(),

    // SVG 图标插件
    createSvgIconsPlugin({
      iconDirs: [path.resolve(process.cwd(), 'src/assets/icons')],
      symbolId: 'icon-[dir]-[name]'
    })
  ]
})
```

### 安装依赖

```bash
npm install -D vite-plugin-svg-icons
```

---

### PWA 支持

```typescript
// ================================
// vite.config.ts（PWA 配置）
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { VitePWA } from 'vite-plugin-pwa'

export default defineConfig({
  plugins: [
    vue(),

    // PWA 插件
    VitePWA({
      registerType: 'autoUpdate',
      manifest: {
        name: 'My App',
        short_name: 'App',
        description: 'My awesome app',
        theme_color: '#ffffff',
        icons: [
          {
            src: '/icon-192x192.png',
            sizes: '192x192',
            type: 'image/png'
          },
          {
            src: '/icon-512x512.png',
            sizes: '512x512',
            type: 'image/png'
          }
        ]
      }
    })
  ]
})
```

### 安装依赖

```bash
npm install -D vite-plugin-pwa
```

---

## 5️⃣ 性能优化配置

### 生产环境优化

```typescript
// ================================
// vite.config.ts（性能优化）
// ================================

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { visualizer } from 'rollup-plugin-visualizer'
import viteCompression from 'vite-plugin-compression'

export default defineConfig({
  plugins: [
    vue(),

    // Gzip 压缩
    viteCompression({
      algorithm: 'gzip',
      ext: '.gz'
    }),

    // 打包体积分析
    visualizer({
      open: true,
      gzipSize: true,
      brotliSize: true
    })
  ],

  build: {
    // 启用 Gzip 压缩
    minify: 'esbuild',

    // Tree-shaking 优化
    rollupOptions: {
      output: {
        manualChunks(id) {
          // 第三方库单独打包
          if (id.includes('node_modules')) {
            return id.toString().split('node_modules/')[1].split('/')[0].toString()
          }
        }
      },
      treeshake: {
        moduleSideEffects: false
      }
    },

    // 启用 CSS 压缩
    cssMinify: true
  }
})
```

### 安装依赖

```bash
npm install -D rollup-plugin-visualizer vite-plugin-compression
```

---

## 🔧 常见问题

### Q1：启动速度慢

**原因**：依赖预构建缓存失效

**解决方案**：
```bash
# 清除缓存
rm -rf node_modules/.vite

# 重新启动
npm run dev
```

### Q2：热更新不生效

**原因**：文件监听失败或配置错误

**解决方案**：
```typescript
// vite.config.ts
export default defineConfig({
  server: {
    watch: {
      usePolling: true  // 使用轮询（适用于 Docker 或 WSL）
    }
  }
})
```

### Q3：构建后路径错误

**原因**：base 配置错误

**解决方案**：
```typescript
// vite.config.ts
export default defineConfig({
  base: '/',  // 根路径部署
  // 或
  base: '/my-app/'  // 子路径部署
})
```

### Q4：TypeScript 类型错误

**原因**：缺少类型声明文件

**解决方案**：
```typescript
// vite-env.d.ts
/// <reference types="vite/client" />

declare module '*.vue' {
  import type { DefineComponent } from 'vue'
  const component: DefineComponent<{}, {}, any>
  export default component
}
```

---

## 📚 相关文档

- [Vue 配置](vue.md)
- [模板使用说明](../guide/usage.md)

---

## 🔗 官方资源

- [Vite 官方文档](https://vitejs.dev/)
- [Vite 插件列表](https://vitejs.dev/plugins/)
- [Rollup 文档](https://rollupjs.org/)

---

> **最后更新**：2025-12-19
> **Vite 版本**：5.0+
