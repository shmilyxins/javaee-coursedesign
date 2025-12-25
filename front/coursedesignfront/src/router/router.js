import {
	createRouter,
	createWebHashHistory
} from 'vue-router';
import AdminDashboard from '../components/AdminDashboard.vue';
import AdminUser from '../components/AdminUser.vue';
import AdminManagement from '../components/AdminManagement.vue';
import AdminQuestion from '../components/AdminQuestion.vue';
import ExamArrangement from '../components/ExamArrangement.vue';
import AdminScore from '../components/AdminScore.vue'
import ScoreStatistics from '../components/ScoreStatistics.vue'
import AdminCategory from '../components/AdminCategory.vue';
import ExamRecord from '../components/ExamRecord.vue';
import ExamRecordDetail from '../components/ExamRecordDetail.vue';
import ExamStatistics from '../components/ExamStatistics.vue';
import AdminPaper from '../components/AdminPaper.vue';
// import PaperAssembly from '../components/PaperAssembly.vue'; // TODO: 待实现组卷管理组件

import Login from '../components/Login.vue';
import UserDashboard from '../components/UserDashboard.vue';
import UserScore from '../components/UserScore.vue';
import WrongQuestion from '../components/WrongQuestion.vue';
import WrongQuestionPractice from '../components/WrongQuestionPractice.vue';
import FavoriteQuestion from '../components/FavoriteQuestion.vue';
import PracticeExam from '../components/PracticeExam.vue';
import ChapterPractice from '../components/ChapterPractice.vue';
import ExamList from '../components/ExamList.vue';
import OnlineExam from '../components/OnlineExam.vue';
import ExamResult from '../components/ExamResult.vue';
import UserProfile from '../components/UserProfile.vue';

const routes = [{
		path: '/',
		redirect: '/login'
	},
	{
		path: '/login',
		component: Login,
	},
	{
		path: '/admin',
		redirect: '/admin/adminDashboard',
		children: [{
				path: 'adminDashboard',
				component: AdminDashboard
			},
			{
				path: 'adminUser',
				component: AdminUser
			},
			{
				path: 'adminManagement',
				component: AdminManagement
			},
			{
				path: 'adminQuestion',
				component: AdminQuestion
			},
			{
				path: 'adminCategory',
				component: AdminCategory
			},
			{
				path: 'examArrangement',
				component: ExamArrangement
			},
			{
				path: 'examRecord',
				component: ExamRecord
			},
			{
				path: 'examRecordDetail',
				component: ExamRecordDetail
			},
			{
				path: 'examStatistics',
				component: ExamStatistics
			},
			{
				path: 'adminScore',
				component: AdminScore
			},
			{
				path: 'scoreStatistics',
				component: ScoreStatistics
			},
			{
				path: 'adminPaper',
				component: AdminPaper
			},
			{
				path: 'userProfile',
				component: UserProfile
			}
		]
	},
	{
		path: '/user',
		redirect: '/user/userDashboard',
		children: [{
				path: 'userDashboard',
				component: UserDashboard
			},
			{
				path: 'userScore',
				component: UserScore
			},
			{
				path: 'examList',
				component: ExamList
			},
			{
				path: 'wrongQuestion',
				component: WrongQuestion
			},
			{
				path: 'wrongQuestionPractice',
				component: WrongQuestionPractice
			},
			{
				path: 'favoriteQuestion',
				component: FavoriteQuestion
			},
			{
				path: 'practiceExam',
				component: PracticeExam
			},
			{
				path: 'chapterPractice',
				component: ChapterPractice
			},
			{
				path: 'practiceExam/:examRecordId',
				component: OnlineExam
			},
			{
				path: 'exam/:examId',
				component: OnlineExam
			},
			{
				path: 'examResult/:examRecordId',
				component: ExamResult
			},
			{
				path: 'userProfile',
				component: UserProfile
			}
		]
	}

];

const router = createRouter({
	history: createWebHashHistory(),
	routes
});

export default router;