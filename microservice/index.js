const express = require('express');
const app = express();
const port = process.env.PORT || 80;

app.get('/', (req, res) => {
  res.send('Namaste from Microservice (ECS) 🤝');
});

app.get('/health', (req, res) => res.send('ok'));

app.listen(port, ()=> console.log(`listening on ${port}`));
