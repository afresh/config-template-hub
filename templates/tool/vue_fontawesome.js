// ================================
// Vue FontAwesome 图标配置
// 适用于：Vue 3 项目
// 位置：src/plugins/fontawesome.ts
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

// 导出组件（在 main.ts 中全局注册）
export default FontAwesomeIcon

// ================================
// 使用方法
// ================================
// 1. 在 main.ts 中导入并注册：
//    import FontAwesomeIcon from './plugins/fontawesome'
//    app.component('FontAwesomeIcon', FontAwesomeIcon)
//
// 2. 在组件中使用：
//    <FontAwesomeIcon icon="user" />
//    <FontAwesomeIcon :icon="['fab', 'github']" />
//    <FontAwesomeIcon icon="heart" size="2x" :style="{ color: 'red' }" />
//    <FontAwesomeIcon icon="spinner" spin />
