<template>
    <div>
      <h1>Upload & Predict</h1>
      
      <FileUpload/>
    </div>
  </template>
  
  <script>
  
  import FileUpload from '../components/FileUpload.vue';
  
  export default {
    components: {
      
      FileUpload,

    }
  };
  </script>
  
  <style scoped>
  h1 {
    text-align: center;
    margin-bottom: 20px;
  }
  </style>
  