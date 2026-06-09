const express = require('express');
const app = express();
const port = process.env.AUTH_SERVICE_PORT || 3001;

app.use(express.json());

app.get('/health', (req, res) => {
    res.json({ status: 'ok', service: 'auth-service' });
});

app.post('/auth/login', (req, res) => {
    res.json({ message: 'Login endpoint' });
});

app.post('/auth/register', (req, res) => {
    res.json({ message: 'Register endpoint' });
});

app.listen(port, () => {
    console.log(`Auth service running on port ${port}`);
});
