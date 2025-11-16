import { createApp } from './app';
import { config } from './config/app';

// Create Express app
const app = createApp();

// Start server
app.listen(config.port, () => {
  console.log(`Server is running on port ${config.port} in ${config.env} mode`);
});