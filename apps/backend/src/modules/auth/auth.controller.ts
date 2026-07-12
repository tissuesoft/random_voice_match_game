import {
  Controller,
  Post,
  Body,
  Get,
  UseGuards,
  Req,
  Res,
  HttpCode,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ConfigService } from '@nestjs/config';
import { Response } from 'express';
import { AuthService } from './auth.service';
import { ForgotPasswordDto, LoginDto, RegisterDto } from './dto/auth.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../database/entities';

@Controller('auth')
export class AuthController {
  constructor(
    private readonly authService: AuthService,
    private readonly config: ConfigService,
  ) {}

  @Post('register')
  register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @Post('login')
  @HttpCode(200)
  login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @Post('forgot-password')
  @HttpCode(200)
  forgotPassword(@Body() dto: ForgotPasswordDto) {
    return this.authService.forgotPassword(dto.email);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  me(@CurrentUser() user: User) {
    return this.authService.sanitize(user);
  }

  @Get('google')
  googleEntry(@Res() res: Response) {
    const id = this.config.get<string>('GOOGLE_CLIENT_ID');
    if (!id) {
      return res.status(501).json({
        message:
          'Google OAuth not configured. Set GOOGLE_CLIENT_ID/SECRET or use POST /auth/google/dev-login / Flutter Google 데모 버튼',
      });
    }
    return res.redirect('/api/auth/google/oauth');
  }

  @Get('google/oauth')
  @UseGuards(AuthGuard('google'))
  googleOAuth() {
    // passport redirects to Google
  }

  @Get('google/callback')
  @UseGuards(AuthGuard('google'))
  googleCallback(@Req() req: { user: User }, @Res() res: Response) {
    const { accessToken } = this.authService.tokenResponse(req.user);
    const redirect = this.config.get<string>(
      'OAUTH_SUCCESS_REDIRECT',
      'http://localhost:8080/oauth/callback',
    );
    return res.redirect(`${redirect}?token=${accessToken}`);
  }

  /** Dev helper when Google OAuth credentials are not configured */
  @Post('google/dev-login')
  @HttpCode(200)
  async googleDevLogin(
    @Body() body: { email?: string; nickname?: string; providerId?: string },
  ) {
    if (this.config.get('NODE_ENV') === 'production') {
      return { error: 'Not available in production' };
    }
    const profile = {
      id: body.providerId || `dev-google-${Date.now()}`,
      displayName: body.nickname || 'GoogleDev',
      emails: [
        {
          value: body.email || `dev${Date.now()}@gmail.com`,
          verified: true,
        },
      ],
    } as unknown as import('passport-google-oauth20').Profile;
    const user = await this.authService.validateGoogleProfile(profile);
    return this.authService.tokenResponse(user);
  }
}
