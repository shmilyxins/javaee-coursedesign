<template>
	<div class="left-container">
		<el-menu router class="sidebar-menu">

		<!-- 管理员专属菜单 -->
			<template v-if="userRole === '0'">
				<el-menu-item index="/admin/adminDashboard">
					<template #title>
						<el-icon>
							<Postcard />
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
							<Document />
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
							<Ticket />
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
							<Ticket />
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
							<Document />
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
							<Reading />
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
							<Document />
						</el-icon>
						<span>错题本</span>
					</template>
				</el-menu-item>
				<el-menu-item index="/user/favoriteQuestion">
					<template #title>
						<el-icon>
							<Document />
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
		Document,
		Ticket,
		Collection,
		Postcard,
		Reading,
		DataAnalysis,
		Monitor,
		Trophy,
	} from '@element-plus/icons-vue'
	export default {
		components: {
			User,
			Document,
			Ticket,
			Collection,
			Postcard,
			Reading,
			DataAnalysis,
			Monitor,
			Trophy,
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