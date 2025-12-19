# Vue 3 配置与最佳实践

## 📌 适用场景

本页面提供 Vue 3 项目的常用配置和最佳实践，包括：

- **FontAwesome 图标集成**：完整的图标库配置
- **组件封装**：可复用的图标组件
- **响应式布局**：移动端适配方案
- **TypeScript 集成**：类型安全的 Vue 3 开发

---

## 🎯 Vue 3 核心特性

| 特性 | 说明 |
|------|------|
| **Composition API** | 更好的逻辑组织和复用 |
| **<script setup>** | 简化组件定义，性能更优 |
| **TypeScript 支持** | 原生 TypeScript 支持 |
| **性能优化** | 更快的渲染和更小的包体积 |

---

## 1️⃣ FontAwesome 图标集成

### 完整配置

```typescript
// ================================
// src/plugins/fontawesome.ts
// FontAwesome 图标库配置
// ================================

import { library } from '@fortawesome/fontawesome-svg-core'
import { FontAwesomeIcon } from '@fortawesome/vue-fontawesome'

// 导入图标（按需导入，减小包体积）
import {
  faUser,
  faHome,
  faCog,
  faSearch,
  faBell,
  faEnvelope,
  faHeart,
  faStar,
  faTrash,
  faEdit,
  faPlus,
  faMinus,
  faCheck,
  faTimes,
  faChevronDown,
  faChevronUp,
  faChevronLeft,
  faChevronRight,
  faBars,
  faSpinner
} from '@fortawesome/free-solid-svg-icons'

// 品牌图标
import {
  faGithub,
  faTwitter,
  faFacebook,
  faLinkedin
} from '@fortawesome/free-brands-svg-icons'

// 常规图标
import {
  faCircle,
  faSquare
} from '@fortawesome/free-regular-svg-icons'

// 添加图标到库
library.add(
  // Solid 图标
  faUser,
  faHome,
  faCog,
  faSearch,
  faBell,
  faEnvelope,
  faHeart,
  faStar,
  faTrash,
  faEdit,
  faPlus,
  faMinus,
  faCheck,
  faTimes,
  faChevronDown,
  faChevronUp,
  faChevronLeft,
  faChevronRight,
  faBars,
  faSpinner,

  // 品牌图标
  faGithub,
  faTwitter,
  faFacebook,
  faLinkedin,

  // 常规图标
  faCircle,
  faSquare
)

export default FontAwesomeIcon
```

---

### 在 main.ts 中注册

```typescript
// ================================
// src/main.ts
// ================================

import { createApp } from 'vue'
import App from './App.vue'
import FontAwesomeIcon from './plugins/fontawesome'

const app = createApp(App)

// 全局注册图标组件
app.component('FontAwesomeIcon', FontAwesomeIcon)

app.mount('#app')
```

---

### 安装依赖

```bash
# 安装核心库和图标包
npm install @fortawesome/fontawesome-svg-core
npm install @fortawesome/free-solid-svg-icons
npm install @fortawesome/free-brands-svg-icons
npm install @fortawesome/free-regular-svg-icons
npm install @fortawesome/vue-fontawesome@latest-3
```

---

### 组件中使用

```vue
<!-- ================================ -->
<!-- 基本使用 -->
<!-- ================================ -->

<template>
  <!-- 直接使用 -->
  <FontAwesomeIcon icon="user" />
  <FontAwesomeIcon icon="home" />

  <!-- 指定图标类型 -->
  <FontAwesomeIcon :icon="['fab', 'github']" />  <!-- 品牌图标 -->
  <FontAwesomeIcon :icon="['far', 'circle']" />  <!-- 常规图标 -->
  <FontAwesomeIcon :icon="['fas', 'user']" />    <!-- Solid 图标（默认） -->

  <!-- 自定义样式 -->
  <FontAwesomeIcon
    icon="heart"
    size="2x"
    :style="{ color: 'red' }"
  />

  <!-- 旋转动画（加载图标） -->
  <FontAwesomeIcon icon="spinner" spin />

  <!-- 固定宽度（对齐） -->
  <FontAwesomeIcon icon="user" fixed-width />
</template>

<script setup lang="ts">
// 无需导入，已全局注册
</script>
```

---

## 2️⃣ 图标组件封装

### 可复用的图标组件

```vue
<!-- ================================ -->
<!-- src/components/Icon.vue -->
<!-- 封装的图标组件 -->
<!-- ================================ -->

<template>
  <FontAwesomeIcon
    :icon="iconName"
    :size="size"
    :spin="spin"
    :pulse="pulse"
    :fixed-width="fixedWidth"
    :class="['icon', className]"
    :style="{ color: color }"
  />
</template>

<script setup lang="ts">
import { computed } from 'vue'

interface Props {
  name: string           // 图标名称
  size?: string          // 尺寸：xs, sm, lg, 2x, 3x 等
  color?: string         // 颜色
  spin?: boolean         // 旋转动画
  pulse?: boolean        // 脉冲动画
  fixedWidth?: boolean   // 固定宽度
  type?: 'solid' | 'regular' | 'brands'  // 图标类型
  className?: string     // 自定义类名
}

const props = withDefaults(defineProps<Props>(), {
  size: '1x',
  spin: false,
  pulse: false,
  fixedWidth: false,
  type: 'solid',
  className: ''
})

// 计算图标名称
const iconName = computed(() => {
  const prefixMap = {
    solid: 'fas',
    regular: 'far',
    brands: 'fab'
  }
  return [prefixMap[props.type], props.name]
})
</script>

<style scoped>
.icon {
  display: inline-block;
  vertical-align: middle;
}
</style>
```

---

### 使用封装的组件

```vue
<!-- ================================ -->
<!-- 使用示例 -->
<!-- ================================ -->

<template>
  <!-- 基本使用 -->
  <Icon name="user" />

  <!-- 自定义尺寸和颜色 -->
  <Icon name="heart" size="2x" color="#ff0000" />

  <!-- 品牌图标 -->
  <Icon name="github" type="brands" size="3x" />

  <!-- 加载动画 -->
  <Icon name="spinner" spin color="#1890ff" />

  <!-- 按钮中使用 -->
  <button>
    <Icon name="plus" /> 添加
  </button>
</template>

<script setup lang="ts">
import Icon from '@/components/Icon.vue'
</script>
```

---

## 3️⃣ 响应式布局配置

### 移动端适配方案

```vue
<!-- ================================ -->
<!-- src/App.vue -->
<!-- 响应式布局示例 -->
<!-- ================================ -->

<template>
  <div class="app" :class="{ mobile: isMobile }">
    <header class="header">
      <Icon name="bars" @click="toggleMenu" v-if="isMobile" />
      <h1>My App</h1>
    </header>

    <main class="main">
      <router-view />
    </main>

    <footer class="footer">
      <p>&copy; 2025 My App</p>
    </footer>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import Icon from '@/components/Icon.vue'

const isMobile = ref(false)

// 检测屏幕宽度
const checkMobile = () => {
  isMobile.value = window.innerWidth < 768
}

// 切换菜单
const toggleMenu = () => {
  console.log('Toggle menu')
}

onMounted(() => {
  checkMobile()
  window.addEventListener('resize', checkMobile)
})

onUnmounted(() => {
  window.removeEventListener('resize', checkMobile)
})
</script>

<style scoped>
.app {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.header {
  padding: 1rem;
  background: #1890ff;
  color: white;
}

.main {
  flex: 1;
  padding: 1rem;
}

.footer {
  padding: 1rem;
  text-align: center;
  background: #f0f0f0;
}

/* 移动端样式 */
.app.mobile .header {
  padding: 0.5rem;
}

.app.mobile .main {
  padding: 0.5rem;
}

/* 响应式断点 */
@media (max-width: 768px) {
  .header h1 {
    font-size: 1.2rem;
  }
}
</style>
```

---

### 使用 Composable 管理响应式状态

```typescript
// ================================
// src/composables/useResponsive.ts
// 响应式工具函数
// ================================

import { ref, onMounted, onUnmounted } from 'vue'

export function useResponsive() {
  const isMobile = ref(false)
  const isTablet = ref(false)
  const isDesktop = ref(false)

  const checkDevice = () => {
    const width = window.innerWidth

    isMobile.value = width < 768
    isTablet.value = width >= 768 && width < 1024
    isDesktop.value = width >= 1024
  }

  onMounted(() => {
    checkDevice()
    window.addEventListener('resize', checkDevice)
  })

  onUnmounted(() => {
    window.removeEventListener('resize', checkDevice)
  })

  return {
    isMobile,
    isTablet,
    isDesktop
  }
}
```

---

### 在组件中使用

```vue
<template>
  <div :class="{ mobile: isMobile, tablet: isTablet, desktop: isDesktop }">
    <p v-if="isMobile">移动端视图</p>
    <p v-else-if="isTablet">平板视图</p>
    <p v-else>桌面端视图</p>
  </div>
</template>

<script setup lang="ts">
import { useResponsive } from '@/composables/useResponsive'

const { isMobile, isTablet, isDesktop } = useResponsive()
</script>
```

---

## 4️⃣ TypeScript 集成

### 完整的 TypeScript 配置

```json
// ================================
// tsconfig.json
// TypeScript 配置
// ================================

{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "module": "ESNext",
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "skipLibCheck": true,

    /* Bundler mode */
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "preserve",

    /* Linting */
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noFallthroughCasesInSwitch": true,

    /* Path Mapping */
    "baseUrl": ".",
    "paths": {
      "@/*": ["src/*"],
      "@components/*": ["src/components/*"],
      "@views/*": ["src/views/*"],
      "@utils/*": ["src/utils/*"]
    }
  },
  "include": ["src/**/*.ts", "src/**/*.d.ts", "src/**/*.tsx", "src/**/*.vue"],
  "references": [{ "path": "./tsconfig.node.json" }]
}
```

---

### 类型定义示例

```typescript
// ================================
// src/types/index.ts
// 全局类型定义
// ================================

// 用户类型
export interface User {
  id: number
  name: string
  email: string
  avatar?: string
}

// API 响应类型
export interface ApiResponse<T = any> {
  code: number
  message: string
  data: T
}

// 图标组件 Props 类型
export interface IconProps {
  name: string
  size?: string
  color?: string
  spin?: boolean
  type?: 'solid' | 'regular' | 'brands'
}
```

---

## 🔧 常见问题

### Q1：FontAwesome 图标不显示

**原因**：图标未添加到库或组件未注册

**解决方案**：
```typescript
// 1. 确保图标已导入并添加到库
import { faUser } from '@fortawesome/free-solid-svg-icons'
library.add(faUser)

// 2. 确保组件已全局注册
app.component('FontAwesomeIcon', FontAwesomeIcon)
```

### Q2：TypeScript 类型错误

**原因**：缺少类型声明文件

**解决方案**：
```typescript
// src/vite-env.d.ts
/// <reference types="vite/client" />

declare module '*.vue' {
  import type { DefineComponent } from 'vue'
  const component: DefineComponent<{}, {}, any>
  export default component
}
```

### Q3：响应式布局不生效

**原因**：CSS 单位或断点设置错误

**解决方案**：
```css
/* 使用正确的响应式单位 */
@media (max-width: 768px) {
  .container {
    padding: 1rem;
  }
}
```

---

## 📚 相关文档

- [Vite 配置](vite.md)
- [模板使用说明](../guide/usage.md)

---

## 🔗 官方资源

- [Vue 3 官方文档](https://vuejs.org/)
- [FontAwesome Vue 文档](https://fontawesome.com/docs/web/use-with/vue/)
- [Vue TypeScript 指南](https://vuejs.org/guide/typescript/overview.html)

---

> **最后更新**：2025-12-19
> **Vue 版本**：3.4+、FontAwesome 6.5+
