import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Game } from '../../database/entities';
import { PLAY_STYLE_LABELS_KO, PLAY_STYLE_TAGS } from '../../common/utils/constants';

@Injectable()
export class GamesService {
  constructor(
    @InjectRepository(Game) private readonly games: Repository<Game>,
  ) {}

  findAll() {
    return this.games.find({
      where: { isActive: true },
      order: { sortOrder: 'ASC' },
    });
  }

  findById(id: string) {
    return this.games.findOne({ where: { id } });
  }

  playStyles() {
    return PLAY_STYLE_TAGS.map((tag) => ({
      tag,
      labelKo: PLAY_STYLE_LABELS_KO[tag],
    }));
  }
}
