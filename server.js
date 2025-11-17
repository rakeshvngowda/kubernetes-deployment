import express from 'express';
const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
    console.log(`Received request from ${req.hostname} at ${new Date().toISOString()}`);
    res.send('Hello, World!');
});

app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
    console.log(`Server is accessible at http://localhost:${PORT}/`);
});