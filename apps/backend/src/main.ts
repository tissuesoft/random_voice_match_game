import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  const config = app.get(ConfigService);

  app.setGlobalPrefix(config.get('API_PREFIX', 'api'));
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  const origins = (config.get('CORS_ORIGINS') || '*')
    .split(',')
    .map((s: string) => s.trim());
  app.enableCors({
    origin: origins.includes('*') ? true : origins,
    credentials: true,
  });

  const port = Number(config.get('PORT', 3000));
  await app.listen(port);
  console.log(`GameLink API listening on http://localhost:${port}/api`);
  console.log(`Socket.IO on http://localhost:${port}`);
}
bootstrap();
