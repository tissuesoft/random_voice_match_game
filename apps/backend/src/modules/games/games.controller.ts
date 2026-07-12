import { Controller, Get, UseGuards } from '@nestjs/common';
import { GamesService } from './games.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';

@Controller('games')
export class GamesController {
  constructor(private readonly gamesService: GamesService) {}

  @Get()
  @UseGuards(JwtAuthGuard)
  list() {
    return this.gamesService.findAll();
  }

  @Get('play-styles')
  @UseGuards(JwtAuthGuard)
  playStyles() {
    return this.gamesService.playStyles();
  }
}
