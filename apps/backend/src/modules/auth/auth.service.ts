import {
  BadRequestException,
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import * as bcrypt from 'bcrypt';
import { Profile as GoogleProfile } from 'passport-google-oauth20';
import { UsersService } from '../users/users.service';
import { User } from '../../database/entities';
import { LoginDto, RegisterDto } from './dto/auth.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
    private readonly config: ConfigService,
  ) {}

  async register(dto: RegisterDto) {
    const existing = await this.usersService.findByEmail(dto.email);
    if (existing) {
      throw new ConflictException('Email already registered');
    }
    if (dto.password.length < 8) {
      throw new BadRequestException('Password must be at least 8 characters');
    }
    const passwordHash = await bcrypt.hash(dto.password, 10);
    const user = await this.usersService.createLocal({
      email: dto.email.toLowerCase(),
      passwordHash,
      nickname: dto.nickname,
    });
    return this.tokenResponse(user);
  }

  async login(dto: LoginDto) {
    const user = await this.usersService.findByEmail(dto.email.toLowerCase());
    if (!user || !user.passwordHash) {
      throw new UnauthorizedException('Invalid credentials');
    }
    const ok = await bcrypt.compare(dto.password, user.passwordHash);
    if (!ok) {
      throw new UnauthorizedException('Invalid credentials');
    }
    if (user.isBanned) {
      throw new UnauthorizedException('Account banned');
    }
    return this.tokenResponse(user);
  }

  async validateGoogleProfile(profile: GoogleProfile): Promise<User> {
    const email = profile.emails?.[0]?.value?.toLowerCase();
    const providerId = profile.id;
    if (!providerId) {
      throw new BadRequestException('Invalid Google profile');
    }
    let user = await this.usersService.findByProvider('google', providerId);
    if (!user && email) {
      user = await this.usersService.findByEmail(email);
    }
    if (!user) {
      user = await this.usersService.createOAuth({
        email: email ?? null,
        provider: 'google',
        providerId,
        nickname:
          profile.displayName?.slice(0, 20) ||
          email?.split('@')[0] ||
          `user_${providerId.slice(0, 6)}`,
      });
    } else if (user.provider !== 'google') {
      await this.usersService.linkGoogle(user.id, providerId);
      user = (await this.usersService.findById(user.id))!;
    }
    return user;
  }

  tokenResponse(user: User) {
    const payload = { sub: user.id, email: user.email };
    const accessToken = this.jwtService.sign(payload, {
      expiresIn: this.config.get('JWT_EXPIRES_IN', '7d'),
    });
    return {
      accessToken,
      user: this.sanitize(user),
    };
  }

  /** Password reset stub — structure only */
  async forgotPassword(email: string) {
    const user = await this.usersService.findByEmail(email.toLowerCase());
    return {
      ok: true,
      message:
        'If the email exists, a reset link would be sent. (MVP stub — not implemented)',
      // V2: generate token, send email
      _debugExists: !!user,
    };
  }

  sanitize(user: User) {
    return {
      id: user.id,
      email: user.email,
      nickname: user.nickname,
      age: user.age,
      gender: user.gender,
      country: user.country,
      language: user.language,
      profileCompleted: user.profileCompleted,
      provider: user.provider,
      favoriteGameIds: user.favoriteGameIds ?? [],
    };
  }
}
