import { createRouter, createWebHistory } from 'vue-router';
import Home from '../views/Home.vue';
import About from '../views/About.vue';
import UploadView from '../views/UploadView.vue';

const routes = [
    { path: '/', component: Home },
    { path: '/about', component: About },
    {
        path: '/upload',
        name: 'Upload',
        component: UploadView
    }
];

const router = createRouter({
    history: createWebHistory(),
    routes,
});

export default router;