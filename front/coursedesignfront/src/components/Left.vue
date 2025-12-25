<template>
	<div class="left-container">
		<div class="sidebar-header">
			<div class="logo-wrapper">
				<el-icon class="logo-icon" :size="28"><FirstAidKit /></el-icon>
				<span class="sidebar-title">中医知识测试</span>
			</div>
		</div>

		<el-menu router class="sidebar-menu">

		<!-- 管理员专属菜单 -->
			<template v-if="userRole === '0'">
				<el-menu-item index="/admin/adminDashboard">
					<template #title>
						<el-icon>
							<Monitor />
						</el-icon>
						<span>系统监控</span>
					</template>
				</el-menu-item>
				<el-sub-menu index="/admin/adminUser">
					<template #title>
						<el-icon>
							<User />
						</el-icon>
						<span>用户中心</span>
					</template>
					<el-menu-item-group>
						<el-menu-item index="/admin/adminUser">用户管理</el-menu-item>
					</el-menu-item-group>
					<el-menu-item-group v-if="username === 'admin'">
						<el-menu-item index="/admin/adminManagement">管理员管理</el-menu-item>
					</el-menu-item-group>
				</el-sub-menu>
				<el-sub-menu index="/admin/adminQuestion">
					<template #title>
						<el-icon>
							<Notebook />
						</el-icon>
						<span>题库中心</span>
					</template>
					<el-menu-item-group>
						<el-menu-item index="/admin/adminQuestion">题库管理</el-menu-item>
					</el-menu-item-group>
					<el-menu-item-group>
						<el-menu-item index="/admin/adminCategory">分类管理</el-menu-item>
					</el-menu-item-group>
				</el-sub-menu>
				<el-sub-menu index="/admin/adminPaper">
					<template #title>
						<el-icon>
							<Tickets />
						</el-icon>
						<span>考试管理</span>
					</template>
					<el-menu-item-group>
						<el-menu-item index="/admin/adminPaper">试卷管理</el-menu-item>
					</el-menu-item-group>
					<el-menu-item-group>
						<el-menu-item index="/admin/examArrangement">考试安排</el-menu-item>
					</el-menu-item-group>
				</el-sub-menu>
				<el-sub-menu index="/admin/examRecord">
					<template #title>
						<el-icon>
							<Calendar />
						</el-icon>
						<span>考试中心</span>
					</template>
					<el-menu-item-group>
						<el-menu-item index="/admin/examRecord">考试记录</el-menu-item>
					</el-menu-item-group>
					<el-menu-item-group>
						<el-menu-item index="/admin/examStatistics">考试统计</el-menu-item>
					</el-menu-item-group>
				</el-sub-menu>
				
				<el-sub-menu index="/admin/adminScore">
					<template #title>
						<el-icon>
							<Medal />
						</el-icon>
						<span>成绩中心</span>
					</template>
					<el-menu-item-group>
						<el-menu-item index="/admin/adminScore">成绩管理</el-menu-item>
					</el-menu-item-group>
					<el-menu-item-group>
						<el-menu-item index="/admin/scoreStatistics">成绩统计</el-menu-item>
					</el-menu-item-group>
				</el-sub-menu>

			</template>

			<!-- 普通用户专属菜单 -->
			<template v-else>
				<el-menu-item index="/user/userDashboard">
					<template #title>
						<el-icon>
							<DataAnalysis />
						</el-icon>
						<span>数据面板</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/examList">
					<template #title>
						<el-icon>
							<Reading />
						</el-icon>
						<span>考试列表</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/practiceExam">
					<template #title>
						<el-icon>
							<Edit />
						</el-icon>
						<span>模拟练习</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/userScore">
					<template #title>
						<el-icon>
							<Trophy />
						</el-icon>
						<span>成绩单</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/wrongQuestion">
					<template #title>
						<el-icon>
							<Warning />
						</el-icon>
						<span>错题本</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/favoriteQuestion">
					<template #title>
						<el-icon>
							<Star />
						</el-icon>
						<span>我的收藏</span>
					</template>
				</el-menu-item>
			</template>
		</el-menu>
	</div>
</template>

<script>
	import {
		ref,
		onMounted
	} from 'vue';
	import {
		User,
		Notebook,
		Tickets,
		Calendar,
		Postcard,
		Reading,
		DataAnalysis,
		Monitor,
		Trophy,
		FirstAidKit,
		Medal,
		Edit,
		Warning,
		Star,
		PieChart,
	} from '@element-plus/icons-vue'
	export default {
		components: {
			User,
			Notebook,
			Tickets,
			Calendar,
			Postcard,
			Reading,
			DataAnalysis,
			Monitor,
			Trophy,
			FirstAidKit,
			Medal,
			Edit,
			Warning,
			Star,
			PieChart,
		},
		setup() {
			const userRole = ref(''); // 存储用户角色（0：管理员，其他：普通用户）
			const username = ref(''); // 存储用户名

			onMounted(() => {
				// 从localStorage获取用户角色（登录时已存储）
				userRole.value = localStorage.getItem('userRole') || '';
				// 从localStorage获取用户名
				username.value = localStorage.getItem('username') || '';
			});

			return {
				userRole,
				username
			};
		}
	};
</script>

<style scoped>
/* 侧边栏容器 - 不再设置背景和高度，由父容器控制 */
.left-container {
	width: 100%;
	display: flex;
	flex-direction: column;
	flex: 1;
	min-height: 100%; /* 确保至少占满父容器高度 */
}

/* 侧边栏头部 */
.sidebar-header {
	padding: 20px 16px;
	background: rgba(0, 0, 0, 0.2);
	border-bottom: 1px solid rgba(255, 255, 255, 0.1);
	flex-shrink: 0;
}

.logo-wrapper {
	display: flex;
	align-items: center;
	gap: 12px;
	padding: 0 8px;
}

.logo-icon {
	color: #52c41a;
	animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
	0%, 100% {
		transform: scale(1);
	}
	50% {
		transform: scale(1.05);
	}
}

.sidebar-title {
	font-size: 18px;
	font-weight: 600;
	color: #ffffff;
	letter-spacing: 0.5px;
}

/* 菜单样式 */
.sidebar-menu {
	flex: 1;
	border: none;
	background: transparent;
	overflow-y: auto;
	overflow-x: hidden;
	padding: 8px 0;
}

/* 滚动条样式 */
.sidebar-menu::-webkit-scrollbar {
	width: 4px;
}

.sidebar-menu::-webkit-scrollbar-track {
	background: transparent;
}

.sidebar-menu::-webkit-scrollbar-thumb {
	background: rgba(255, 255, 255, 0.2);
	border-radius: 2px;
}

.sidebar-menu::-webkit-scrollbar-thumb:hover {
	background: rgba(255, 255, 255, 0.3);
}

/* 菜单项基础样式 */
.sidebar-menu :deep(.el-menu-item),
.sidebar-menu :deep(.el-sub-menu__title) {
	height: 50px;
	line-height: 50px;
	padding: 0 20px !important;
	margin: 4px 12px;
	border-radius: 12px;
	color: rgba(255, 255, 255, 0.85);
	transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
	position: relative;
	overflow: hidden;
}

/* 菜单项悬停效果 */
.sidebar-menu :deep(.el-menu-item:hover),
.sidebar-menu :deep(.el-sub-menu__title:hover) {
	background: rgba(82, 196, 26, 0.15) !important;
	color: #52c41a;
	transform: translateX(4px);
}

/* 菜单项激活状态 */
.sidebar-menu :deep(.el-menu-item.is-active) {
	background: linear-gradient(90deg, rgba(82, 196, 26, 0.25), rgba(82, 196, 26, 0.1)) !important;
	color: #52c41a;
	font-weight: 600;
	box-shadow: 0 2px 8px rgba(82, 196, 26, 0.3);
}

.sidebar-menu :deep(.el-menu-item.is-active::before) {
	content: '';
	position: absolute;
	left: 0;
	top: 50%;
	transform: translateY(-50%);
	width: 3px;
	height: 24px;
	background: #52c41a;
	border-radius: 0 3px 3px 0;
}

/* 图标样式 */
.menu-icon {
	font-size: 18px;
	margin-right: 8px;
	transition: all 0.3s;
}

.sidebar-menu :deep(.el-menu-item:hover) .menu-icon,
.sidebar-menu :deep(.el-sub-menu__title:hover) .menu-icon {
	transform: scale(1.1);
}

.sidebar-menu :deep(.el-menu-item.is-active) .menu-icon {
	color: #52c41a;
}

/* 菜单文字 */
.menu-text {
	font-size: 14px;
	letter-spacing: 0.3px;
}

/* 子菜单样式 */
.sidebar-menu :deep(.el-sub-menu) {
	margin-bottom: 4px;
}

.sidebar-menu :deep(.el-sub-menu .el-menu) {
	background: rgba(0, 0, 0, 0.2) !important;
}

.sidebar-menu :deep(.el-sub-menu .el-menu-item) {
	height: 44px;
	line-height: 44px;
	padding: 0 20px !important;
	padding-left: 56px !important;
	margin: 2px 12px;
	border-radius: 8px;
	color: rgba(255, 255, 255, 0.7);
	font-size: 13px;
}

.sidebar-menu :deep(.el-sub-menu .el-menu-item:hover) {
	background: rgba(82, 196, 26, 0.1) !important;
	color: #52c41a;
}

.sidebar-menu :deep(.el-sub-menu .el-menu-item.is-active) {
	background: rgba(82, 196, 26, 0.2) !important;
	color: #52c41a;
}

.sidebar-menu :deep(.el-sub-menu .el-menu-item .el-icon) {
	margin-right: 6px;
	font-size: 16px;
}

/* 子菜单展开箭头 */
.sidebar-menu :deep(.el-sub-menu__icon-arrow) {
	color: rgba(255, 255, 255, 0.5);
	transition: all 0.3s;
}

.sidebar-menu :deep(.el-sub-menu.is-opened > .el-sub-menu__title .el-sub-menu__icon-arrow) {
	transform: rotate(180deg);
}

/* 特殊菜单项颜色 */
.menu-item-dashboard :deep(.el-icon) {
	color: #1890ff;
}

.submenu-user :deep(.el-sub-menu__title .el-icon) {
	color: #1890ff;
}

.submenu-question :deep(.el-sub-menu__title .el-icon) {
	color: #722ed1;
}

.submenu-paper :deep(.el-sub-menu__title .el-icon) {
	color: #fa8c16;
}

.submenu-exam :deep(.el-sub-menu__title .el-icon) {
	color: #13c2c2;
}

.submenu-score :deep(.el-sub-menu__title .el-icon) {
	color: #f5222d;
}

/* 子菜单图标组样式 */
.sidebar-menu :deep(.el-menu-item .el-icon) {
	color: inherit;
	opacity: 0.8;
	transition: all 0.3s;
}

.sidebar-menu :deep(.el-menu-item:hover .el-icon) {
	opacity: 1;
}

/* 菜单组标题隐藏 */
.sidebar-menu :deep(.el-menu-item-group__title) {
	display: none;
}

/* 动画效果 */
@keyframes slideIn {
	from {
		opacity: 0;
		transform: translateX(-20px);
	}
	to {
		opacity: 1;
		transform: translateX(0);
	}
}

.sidebar-menu :deep(.el-menu-item),
.sidebar-menu :deep(.el-sub-menu) {
	animation: slideIn 0.3s ease-out backwards;
}

.sidebar-menu :deep(.el-menu-item:nth-child(1)) { animation-delay: 0.05s; }
.sidebar-menu :deep(.el-menu-item:nth-child(2)) { animation-delay: 0.1s; }
.sidebar-menu :deep(.el-menu-item:nth-child(3)) { animation-delay: 0.15s; }
.sidebar-menu :deep(.el-menu-item:nth-child(4)) { animation-delay: 0.2s; }
.sidebar-menu :deep(.el-menu-item:nth-child(5)) { animation-delay: 0.25s; }
.sidebar-menu :deep(.el-menu-item:nth-child(6)) { animation-delay: 0.3s; }
</style>