// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSongCollection on Isar {
  IsarCollection<Song> get songs => this.collection();
}

const SongSchema = CollectionSchema(
  name: r'Song',
  id: -5548886644249537934,
  properties: {
    r'album': PropertySchema(id: 0, name: r'album', type: IsarType.string),
    r'artPath': PropertySchema(id: 1, name: r'artPath', type: IsarType.string),
    r'artist': PropertySchema(id: 2, name: r'artist', type: IsarType.string),
    r'dateAdded': PropertySchema(
      id: 3,
      name: r'dateAdded',
      type: IsarType.dateTime,
    ),
    r'duration': PropertySchema(id: 4, name: r'duration', type: IsarType.long),
    r'equalizerGains': PropertySchema(
      id: 5,
      name: r'equalizerGains',
      type: IsarType.doubleList,
    ),
    r'genre': PropertySchema(id: 6, name: r'genre', type: IsarType.string),
    r'hasCustomEqualizer': PropertySchema(
      id: 7,
      name: r'hasCustomEqualizer',
      type: IsarType.bool,
    ),
    r'isFavorite': PropertySchema(
      id: 8,
      name: r'isFavorite',
      type: IsarType.bool,
    ),
    r'lastPlayed': PropertySchema(
      id: 9,
      name: r'lastPlayed',
      type: IsarType.dateTime,
    ),
    r'lastPositionMs': PropertySchema(
      id: 10,
      name: r'lastPositionMs',
      type: IsarType.long,
    ),
    r'lyrics': PropertySchema(id: 11, name: r'lyrics', type: IsarType.string),
    r'lyricsOffsetMs': PropertySchema(
      id: 12,
      name: r'lyricsOffsetMs',
      type: IsarType.long,
    ),
    r'needsEnrichment': PropertySchema(
      id: 13,
      name: r'needsEnrichment',
      type: IsarType.bool,
    ),
    r'path': PropertySchema(id: 14, name: r'path', type: IsarType.string),
    r'playCount': PropertySchema(
      id: 15,
      name: r'playCount',
      type: IsarType.long,
    ),
    r'searchTerms': PropertySchema(
      id: 16,
      name: r'searchTerms',
      type: IsarType.stringList,
    ),
    r'title': PropertySchema(id: 17, name: r'title', type: IsarType.string),
    r'totalListenedMs': PropertySchema(
      id: 18,
      name: r'totalListenedMs',
      type: IsarType.long,
    ),
    r'trackNumber': PropertySchema(
      id: 19,
      name: r'trackNumber',
      type: IsarType.long,
    ),
    r'year': PropertySchema(id: 20, name: r'year', type: IsarType.long),
  },

  estimateSize: _songEstimateSize,
  serialize: _songSerialize,
  deserialize: _songDeserialize,
  deserializeProp: _songDeserializeProp,
  idName: r'id',
  indexes: {
    r'path': IndexSchema(
      id: 8756705481922369689,
      name: r'path',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'path',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'title': IndexSchema(
      id: -7636685945352118059,
      name: r'title',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'title',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'artist': IndexSchema(
      id: 5842945185359817302,
      name: r'artist',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'artist',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'album': IndexSchema(
      id: 6222745341035631462,
      name: r'album',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'album',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'dateAdded': IndexSchema(
      id: 7425792204428031576,
      name: r'dateAdded',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dateAdded',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'lastPlayed': IndexSchema(
      id: -8420677377986255979,
      name: r'lastPlayed',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'lastPlayed',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'needsEnrichment': IndexSchema(
      id: -4945567894735340119,
      name: r'needsEnrichment',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'needsEnrichment',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'searchTerms': IndexSchema(
      id: 255720506161592250,
      name: r'searchTerms',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'searchTerms',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _songGetId,
  getLinks: _songGetLinks,
  attach: _songAttach,
  version: '3.4.1',
);

int _songEstimateSize(
  Song object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.album;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.artPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.artist;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.equalizerGains;
    if (value != null) {
      bytesCount += 3 + value.length * 8;
    }
  }
  {
    final value = object.genre;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.lyrics;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.path.length * 3;
  bytesCount += 3 + object.searchTerms.length * 3;
  {
    for (var i = 0; i < object.searchTerms.length; i++) {
      final value = object.searchTerms[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _songSerialize(
  Song object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.album);
  writer.writeString(offsets[1], object.artPath);
  writer.writeString(offsets[2], object.artist);
  writer.writeDateTime(offsets[3], object.dateAdded);
  writer.writeLong(offsets[4], object.duration);
  writer.writeDoubleList(offsets[5], object.equalizerGains);
  writer.writeString(offsets[6], object.genre);
  writer.writeBool(offsets[7], object.hasCustomEqualizer);
  writer.writeBool(offsets[8], object.isFavorite);
  writer.writeDateTime(offsets[9], object.lastPlayed);
  writer.writeLong(offsets[10], object.lastPositionMs);
  writer.writeString(offsets[11], object.lyrics);
  writer.writeLong(offsets[12], object.lyricsOffsetMs);
  writer.writeBool(offsets[13], object.needsEnrichment);
  writer.writeString(offsets[14], object.path);
  writer.writeLong(offsets[15], object.playCount);
  writer.writeStringList(offsets[16], object.searchTerms);
  writer.writeString(offsets[17], object.title);
  writer.writeLong(offsets[18], object.totalListenedMs);
  writer.writeLong(offsets[19], object.trackNumber);
  writer.writeLong(offsets[20], object.year);
}

Song _songDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Song();
  object.album = reader.readStringOrNull(offsets[0]);
  object.artPath = reader.readStringOrNull(offsets[1]);
  object.artist = reader.readStringOrNull(offsets[2]);
  object.dateAdded = reader.readDateTime(offsets[3]);
  object.duration = reader.readLongOrNull(offsets[4]);
  object.equalizerGains = reader.readDoubleList(offsets[5]);
  object.genre = reader.readStringOrNull(offsets[6]);
  object.hasCustomEqualizer = reader.readBool(offsets[7]);
  object.id = id;
  object.isFavorite = reader.readBool(offsets[8]);
  object.lastPlayed = reader.readDateTimeOrNull(offsets[9]);
  object.lastPositionMs = reader.readLong(offsets[10]);
  object.lyrics = reader.readStringOrNull(offsets[11]);
  object.lyricsOffsetMs = reader.readLongOrNull(offsets[12]);
  object.needsEnrichment = reader.readBool(offsets[13]);
  object.path = reader.readString(offsets[14]);
  object.playCount = reader.readLong(offsets[15]);
  object.title = reader.readString(offsets[17]);
  object.totalListenedMs = reader.readLong(offsets[18]);
  object.trackNumber = reader.readLongOrNull(offsets[19]);
  object.year = reader.readLongOrNull(offsets[20]);
  return object;
}

P _songDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleList(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readLongOrNull(offset)) as P;
    case 13:
      return (reader.readBool(offset)) as P;
    case 14:
      return (reader.readString(offset)) as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (reader.readStringList(offset) ?? []) as P;
    case 17:
      return (reader.readString(offset)) as P;
    case 18:
      return (reader.readLong(offset)) as P;
    case 19:
      return (reader.readLongOrNull(offset)) as P;
    case 20:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _songGetId(Song object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _songGetLinks(Song object) {
  return [];
}

void _songAttach(IsarCollection<dynamic> col, Id id, Song object) {
  object.id = id;
}

extension SongByIndex on IsarCollection<Song> {
  Future<Song?> getByPath(String path) {
    return getByIndex(r'path', [path]);
  }

  Song? getByPathSync(String path) {
    return getByIndexSync(r'path', [path]);
  }

  Future<bool> deleteByPath(String path) {
    return deleteByIndex(r'path', [path]);
  }

  bool deleteByPathSync(String path) {
    return deleteByIndexSync(r'path', [path]);
  }

  Future<List<Song?>> getAllByPath(List<String> pathValues) {
    final values = pathValues.map((e) => [e]).toList();
    return getAllByIndex(r'path', values);
  }

  List<Song?> getAllByPathSync(List<String> pathValues) {
    final values = pathValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'path', values);
  }

  Future<int> deleteAllByPath(List<String> pathValues) {
    final values = pathValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'path', values);
  }

  int deleteAllByPathSync(List<String> pathValues) {
    final values = pathValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'path', values);
  }

  Future<Id> putByPath(Song object) {
    return putByIndex(r'path', object);
  }

  Id putByPathSync(Song object, {bool saveLinks = true}) {
    return putByIndexSync(r'path', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByPath(List<Song> objects) {
    return putAllByIndex(r'path', objects);
  }

  List<Id> putAllByPathSync(List<Song> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'path', objects, saveLinks: saveLinks);
  }
}

extension SongQueryWhereSort on QueryBuilder<Song, Song, QWhere> {
  QueryBuilder<Song, Song, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Song, Song, QAfterWhere> anyTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'title'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhere> anyDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'dateAdded'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhere> anyLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'lastPlayed'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhere> anyNeedsEnrichment() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'needsEnrichment'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhere> anySearchTermsElement() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'searchTerms'),
      );
    });
  }
}

extension SongQueryWhere on QueryBuilder<Song, Song, QWhereClause> {
  QueryBuilder<Song, Song, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> pathEqualTo(String path) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'path', value: [path]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> pathNotEqualTo(String path) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'path',
                lower: [],
                upper: [path],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'path',
                lower: [path],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'path',
                lower: [path],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'path',
                lower: [],
                upper: [path],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleEqualTo(String title) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'title', value: [title]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleNotEqualTo(String title) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'title',
                lower: [],
                upper: [title],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'title',
                lower: [title],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'title',
                lower: [title],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'title',
                lower: [],
                upper: [title],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleGreaterThan(
    String title, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'title',
          lower: [title],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleLessThan(
    String title, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'title',
          lower: [],
          upper: [title],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleBetween(
    String lowerTitle,
    String upperTitle, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'title',
          lower: [lowerTitle],
          includeLower: includeLower,
          upper: [upperTitle],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleStartsWith(
    String TitlePrefix,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'title',
          lower: [TitlePrefix],
          upper: ['$TitlePrefix\u{FFFFF}'],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'title', value: ['']),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.lessThan(indexName: r'title', upper: ['']),
            )
            .addWhereClause(
              IndexWhereClause.greaterThan(indexName: r'title', lower: ['']),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.greaterThan(indexName: r'title', lower: ['']),
            )
            .addWhereClause(
              IndexWhereClause.lessThan(indexName: r'title', upper: ['']),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> artistIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'artist', value: [null]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> artistIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'artist',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> artistEqualTo(String? artist) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'artist', value: [artist]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> artistNotEqualTo(String? artist) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'artist',
                lower: [],
                upper: [artist],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'artist',
                lower: [artist],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'artist',
                lower: [artist],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'artist',
                lower: [],
                upper: [artist],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> albumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'album', value: [null]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> albumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'album',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> albumEqualTo(String? album) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'album', value: [album]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> albumNotEqualTo(String? album) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'album',
                lower: [],
                upper: [album],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'album',
                lower: [album],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'album',
                lower: [album],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'album',
                lower: [],
                upper: [album],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> dateAddedEqualTo(
    DateTime dateAdded,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'dateAdded', value: [dateAdded]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> dateAddedNotEqualTo(
    DateTime dateAdded,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [],
                upper: [dateAdded],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [dateAdded],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [dateAdded],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [],
                upper: [dateAdded],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> dateAddedGreaterThan(
    DateTime dateAdded, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [dateAdded],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> dateAddedLessThan(
    DateTime dateAdded, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [],
          upper: [dateAdded],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> dateAddedBetween(
    DateTime lowerDateAdded,
    DateTime upperDateAdded, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [lowerDateAdded],
          includeLower: includeLower,
          upper: [upperDateAdded],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastPlayed', value: [null]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastPlayed',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedEqualTo(
    DateTime? lastPlayed,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastPlayed', value: [lastPlayed]),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedNotEqualTo(
    DateTime? lastPlayed,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastPlayed',
                lower: [],
                upper: [lastPlayed],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastPlayed',
                lower: [lastPlayed],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastPlayed',
                lower: [lastPlayed],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastPlayed',
                lower: [],
                upper: [lastPlayed],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedGreaterThan(
    DateTime? lastPlayed, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastPlayed',
          lower: [lastPlayed],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedLessThan(
    DateTime? lastPlayed, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastPlayed',
          lower: [],
          upper: [lastPlayed],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> lastPlayedBetween(
    DateTime? lowerLastPlayed,
    DateTime? upperLastPlayed, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastPlayed',
          lower: [lowerLastPlayed],
          includeLower: includeLower,
          upper: [upperLastPlayed],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> needsEnrichmentEqualTo(
    bool needsEnrichment,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'needsEnrichment',
          value: [needsEnrichment],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> needsEnrichmentNotEqualTo(
    bool needsEnrichment,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'needsEnrichment',
                lower: [],
                upper: [needsEnrichment],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'needsEnrichment',
                lower: [needsEnrichment],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'needsEnrichment',
                lower: [needsEnrichment],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'needsEnrichment',
                lower: [],
                upper: [needsEnrichment],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementEqualTo(
    String searchTermsElement,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'searchTerms',
          value: [searchTermsElement],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementNotEqualTo(
    String searchTermsElement,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchTerms',
                lower: [],
                upper: [searchTermsElement],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchTerms',
                lower: [searchTermsElement],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchTerms',
                lower: [searchTermsElement],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchTerms',
                lower: [],
                upper: [searchTermsElement],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementGreaterThan(
    String searchTermsElement, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchTerms',
          lower: [searchTermsElement],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementLessThan(
    String searchTermsElement, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchTerms',
          lower: [],
          upper: [searchTermsElement],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementBetween(
    String lowerSearchTermsElement,
    String upperSearchTermsElement, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchTerms',
          lower: [lowerSearchTermsElement],
          includeLower: includeLower,
          upper: [upperSearchTermsElement],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementStartsWith(
    String SearchTermsElementPrefix,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchTerms',
          lower: [SearchTermsElementPrefix],
          upper: ['$SearchTermsElementPrefix\u{FFFFF}'],
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'searchTerms', value: ['']),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterWhereClause> searchTermsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.lessThan(indexName: r'searchTerms', upper: ['']),
            )
            .addWhereClause(
              IndexWhereClause.greaterThan(
                indexName: r'searchTerms',
                lower: [''],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.greaterThan(
                indexName: r'searchTerms',
                lower: [''],
              ),
            )
            .addWhereClause(
              IndexWhereClause.lessThan(indexName: r'searchTerms', upper: ['']),
            );
      }
    });
  }
}

extension SongQueryFilter on QueryBuilder<Song, Song, QFilterCondition> {
  QueryBuilder<Song, Song, QAfterFilterCondition> albumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'album'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'album'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'album',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'album',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'album', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> albumIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'album', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artist',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artist',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> artistIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> dateAddedEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dateAdded', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> dateAddedGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dateAdded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> dateAddedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dateAdded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> dateAddedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dateAdded',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'duration'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'duration'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'duration', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'duration',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'duration',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> durationBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'duration',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'equalizerGains'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'equalizerGains'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'equalizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition>
  equalizerGainsElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'equalizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'equalizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'equalizerGains',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'equalizerGains', length, true, length, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'equalizerGains', 0, true, 0, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'equalizerGains', 0, false, 999999, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'equalizerGains', 0, true, length, include);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition>
  equalizerGainsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'equalizerGains', length, include, 999999, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> equalizerGainsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'equalizerGains',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'genre'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'genre'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'genre',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'genre',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'genre', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> genreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'genre', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> hasCustomEqualizerEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasCustomEqualizer', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> isFavoriteEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isFavorite', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastPlayed'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPlayed'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPlayed', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPlayed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPlayed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPlayedBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPlayed',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPositionMsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPositionMs', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPositionMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPositionMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPositionMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPositionMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lastPositionMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPositionMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lyrics'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lyrics'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyrics',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyrics',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyrics', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyrics', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lyricsOffsetMs'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lyricsOffsetMs'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsOffsetMs', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsOffsetMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsOffsetMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> lyricsOffsetMsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsOffsetMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> needsEnrichmentEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'needsEnrichment', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'path',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'path',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'path',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'path', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> pathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'path', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> playCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playCount', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> playCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> playCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> playCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'searchTerms',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'searchTerms',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'searchTerms',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'searchTerms', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition>
  searchTermsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'searchTerms', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'searchTerms', length, true, length, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'searchTerms', 0, true, 0, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'searchTerms', 0, false, 999999, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'searchTerms', 0, true, length, include);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'searchTerms', length, include, 999999, true);
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> searchTermsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'title',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'title',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> totalListenedMsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'totalListenedMs', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> totalListenedMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'totalListenedMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> totalListenedMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'totalListenedMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> totalListenedMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'totalListenedMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'trackNumber'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'trackNumber'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'trackNumber', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'trackNumber',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'trackNumber',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> trackNumberBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'trackNumber',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'year'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'year'),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'year', value: value),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'year',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'year',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> yearBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'year',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SongQueryObject on QueryBuilder<Song, Song, QFilterCondition> {}

extension SongQueryLinks on QueryBuilder<Song, Song, QFilterCondition> {}

extension SongQuerySortBy on QueryBuilder<Song, Song, QSortBy> {
  QueryBuilder<Song, Song, QAfterSortBy> sortByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByDateAddedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'duration', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'duration', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByGenre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByGenreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByHasCustomEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCustomEqualizer', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByHasCustomEqualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCustomEqualizer', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLastPlayedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLastPositionMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyrics', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyrics', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByLyricsOffsetMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByNeedsEnrichment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsEnrichment', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByNeedsEnrichmentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsEnrichment', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'path', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'path', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByPlayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playCount', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByPlayCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playCount', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTotalListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalListenedMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTotalListenedMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalListenedMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTrackNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackNumber', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByTrackNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackNumber', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> sortByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension SongQuerySortThenBy on QueryBuilder<Song, Song, QSortThenBy> {
  QueryBuilder<Song, Song, QAfterSortBy> thenByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByDateAddedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'duration', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'duration', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByGenre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByGenreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByHasCustomEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCustomEqualizer', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByHasCustomEqualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCustomEqualizer', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLastPlayedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLastPositionMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyrics', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyrics', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByLyricsOffsetMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByNeedsEnrichment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsEnrichment', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByNeedsEnrichmentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsEnrichment', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'path', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'path', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByPlayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playCount', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByPlayCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playCount', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTotalListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalListenedMs', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTotalListenedMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalListenedMs', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTrackNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackNumber', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByTrackNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackNumber', Sort.desc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Song, Song, QAfterSortBy> thenByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension SongQueryWhereDistinct on QueryBuilder<Song, Song, QDistinct> {
  QueryBuilder<Song, Song, QDistinct> distinctByAlbum({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'album', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByArtPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByArtist({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artist', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateAdded');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'duration');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByEqualizerGains() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'equalizerGains');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByGenre({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'genre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByHasCustomEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasCustomEqualizer');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isFavorite');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPlayed');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPositionMs');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByLyrics({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyrics', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsOffsetMs');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByNeedsEnrichment() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'needsEnrichment');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'path', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByPlayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playCount');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctBySearchTerms() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'searchTerms');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByTotalListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalListenedMs');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByTrackNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'trackNumber');
    });
  }

  QueryBuilder<Song, Song, QDistinct> distinctByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'year');
    });
  }
}

extension SongQueryProperty on QueryBuilder<Song, Song, QQueryProperty> {
  QueryBuilder<Song, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Song, String?, QQueryOperations> albumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'album');
    });
  }

  QueryBuilder<Song, String?, QQueryOperations> artPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artPath');
    });
  }

  QueryBuilder<Song, String?, QQueryOperations> artistProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artist');
    });
  }

  QueryBuilder<Song, DateTime, QQueryOperations> dateAddedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateAdded');
    });
  }

  QueryBuilder<Song, int?, QQueryOperations> durationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'duration');
    });
  }

  QueryBuilder<Song, List<double>?, QQueryOperations> equalizerGainsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'equalizerGains');
    });
  }

  QueryBuilder<Song, String?, QQueryOperations> genreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'genre');
    });
  }

  QueryBuilder<Song, bool, QQueryOperations> hasCustomEqualizerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasCustomEqualizer');
    });
  }

  QueryBuilder<Song, bool, QQueryOperations> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isFavorite');
    });
  }

  QueryBuilder<Song, DateTime?, QQueryOperations> lastPlayedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPlayed');
    });
  }

  QueryBuilder<Song, int, QQueryOperations> lastPositionMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPositionMs');
    });
  }

  QueryBuilder<Song, String?, QQueryOperations> lyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyrics');
    });
  }

  QueryBuilder<Song, int?, QQueryOperations> lyricsOffsetMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsOffsetMs');
    });
  }

  QueryBuilder<Song, bool, QQueryOperations> needsEnrichmentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'needsEnrichment');
    });
  }

  QueryBuilder<Song, String, QQueryOperations> pathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'path');
    });
  }

  QueryBuilder<Song, int, QQueryOperations> playCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playCount');
    });
  }

  QueryBuilder<Song, List<String>, QQueryOperations> searchTermsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'searchTerms');
    });
  }

  QueryBuilder<Song, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<Song, int, QQueryOperations> totalListenedMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalListenedMs');
    });
  }

  QueryBuilder<Song, int?, QQueryOperations> trackNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trackNumber');
    });
  }

  QueryBuilder<Song, int?, QQueryOperations> yearProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'year');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetAlbumCollection on Isar {
  IsarCollection<Album> get albums => this.collection();
}

const AlbumSchema = CollectionSchema(
  name: r'Album',
  id: -1355968412107120937,
  properties: {
    r'artPath': PropertySchema(id: 0, name: r'artPath', type: IsarType.string),
    r'artist': PropertySchema(id: 1, name: r'artist', type: IsarType.string),
    r'dateAdded': PropertySchema(
      id: 2,
      name: r'dateAdded',
      type: IsarType.dateTime,
    ),
    r'name': PropertySchema(id: 3, name: r'name', type: IsarType.string),
    r'year': PropertySchema(id: 4, name: r'year', type: IsarType.long),
  },

  estimateSize: _albumEstimateSize,
  serialize: _albumSerialize,
  deserialize: _albumDeserialize,
  deserializeProp: _albumDeserializeProp,
  idName: r'id',
  indexes: {
    r'name': IndexSchema(
      id: 879695947855722453,
      name: r'name',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'name',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'dateAdded': IndexSchema(
      id: 7425792204428031576,
      name: r'dateAdded',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dateAdded',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _albumGetId,
  getLinks: _albumGetLinks,
  attach: _albumAttach,
  version: '3.4.1',
);

int _albumEstimateSize(
  Album object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.artPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.artist;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _albumSerialize(
  Album object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.artPath);
  writer.writeString(offsets[1], object.artist);
  writer.writeDateTime(offsets[2], object.dateAdded);
  writer.writeString(offsets[3], object.name);
  writer.writeLong(offsets[4], object.year);
}

Album _albumDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Album();
  object.artPath = reader.readStringOrNull(offsets[0]);
  object.artist = reader.readStringOrNull(offsets[1]);
  object.dateAdded = reader.readDateTime(offsets[2]);
  object.id = id;
  object.name = reader.readString(offsets[3]);
  object.year = reader.readLongOrNull(offsets[4]);
  return object;
}

P _albumDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _albumGetId(Album object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _albumGetLinks(Album object) {
  return [];
}

void _albumAttach(IsarCollection<dynamic> col, Id id, Album object) {
  object.id = id;
}

extension AlbumByIndex on IsarCollection<Album> {
  Future<Album?> getByName(String name) {
    return getByIndex(r'name', [name]);
  }

  Album? getByNameSync(String name) {
    return getByIndexSync(r'name', [name]);
  }

  Future<bool> deleteByName(String name) {
    return deleteByIndex(r'name', [name]);
  }

  bool deleteByNameSync(String name) {
    return deleteByIndexSync(r'name', [name]);
  }

  Future<List<Album?>> getAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndex(r'name', values);
  }

  List<Album?> getAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'name', values);
  }

  Future<int> deleteAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'name', values);
  }

  int deleteAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'name', values);
  }

  Future<Id> putByName(Album object) {
    return putByIndex(r'name', object);
  }

  Id putByNameSync(Album object, {bool saveLinks = true}) {
    return putByIndexSync(r'name', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByName(List<Album> objects) {
    return putAllByIndex(r'name', objects);
  }

  List<Id> putAllByNameSync(List<Album> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'name', objects, saveLinks: saveLinks);
  }
}

extension AlbumQueryWhereSort on QueryBuilder<Album, Album, QWhere> {
  QueryBuilder<Album, Album, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Album, Album, QAfterWhere> anyDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'dateAdded'),
      );
    });
  }
}

extension AlbumQueryWhere on QueryBuilder<Album, Album, QWhereClause> {
  QueryBuilder<Album, Album, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> nameEqualTo(String name) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'name', value: [name]),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> nameNotEqualTo(String name) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> dateAddedEqualTo(
    DateTime dateAdded,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'dateAdded', value: [dateAdded]),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> dateAddedNotEqualTo(
    DateTime dateAdded,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [],
                upper: [dateAdded],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [dateAdded],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [dateAdded],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dateAdded',
                lower: [],
                upper: [dateAdded],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> dateAddedGreaterThan(
    DateTime dateAdded, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [dateAdded],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> dateAddedLessThan(
    DateTime dateAdded, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [],
          upper: [dateAdded],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterWhereClause> dateAddedBetween(
    DateTime lowerDateAdded,
    DateTime upperDateAdded, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'dateAdded',
          lower: [lowerDateAdded],
          includeLower: includeLower,
          upper: [upperDateAdded],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AlbumQueryFilter on QueryBuilder<Album, Album, QFilterCondition> {
  QueryBuilder<Album, Album, QAfterFilterCondition> artPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artist',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artist',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> artistIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> dateAddedEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dateAdded', value: value),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> dateAddedGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dateAdded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> dateAddedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dateAdded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> dateAddedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dateAdded',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'year'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'year'),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'year', value: value),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'year',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'year',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Album, Album, QAfterFilterCondition> yearBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'year',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AlbumQueryObject on QueryBuilder<Album, Album, QFilterCondition> {}

extension AlbumQueryLinks on QueryBuilder<Album, Album, QFilterCondition> {}

extension AlbumQuerySortBy on QueryBuilder<Album, Album, QSortBy> {
  QueryBuilder<Album, Album, QAfterSortBy> sortByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByDateAddedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> sortByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension AlbumQuerySortThenBy on QueryBuilder<Album, Album, QSortThenBy> {
  QueryBuilder<Album, Album, QAfterSortBy> thenByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByDateAddedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateAdded', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Album, Album, QAfterSortBy> thenByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension AlbumQueryWhereDistinct on QueryBuilder<Album, Album, QDistinct> {
  QueryBuilder<Album, Album, QDistinct> distinctByArtPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Album, Album, QDistinct> distinctByArtist({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artist', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Album, Album, QDistinct> distinctByDateAdded() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateAdded');
    });
  }

  QueryBuilder<Album, Album, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Album, Album, QDistinct> distinctByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'year');
    });
  }
}

extension AlbumQueryProperty on QueryBuilder<Album, Album, QQueryProperty> {
  QueryBuilder<Album, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Album, String?, QQueryOperations> artPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artPath');
    });
  }

  QueryBuilder<Album, String?, QQueryOperations> artistProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artist');
    });
  }

  QueryBuilder<Album, DateTime, QQueryOperations> dateAddedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateAdded');
    });
  }

  QueryBuilder<Album, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Album, int?, QQueryOperations> yearProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'year');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetArtistCollection on Isar {
  IsarCollection<Artist> get artists => this.collection();
}

const ArtistSchema = CollectionSchema(
  name: r'Artist',
  id: 3750894727498641923,
  properties: {
    r'artPath': PropertySchema(id: 0, name: r'artPath', type: IsarType.string),
    r'artistImageLocked': PropertySchema(
      id: 1,
      name: r'artistImageLocked',
      type: IsarType.bool,
    ),
    r'artistImageUrl': PropertySchema(
      id: 2,
      name: r'artistImageUrl',
      type: IsarType.string,
    ),
    r'name': PropertySchema(id: 3, name: r'name', type: IsarType.string),
  },

  estimateSize: _artistEstimateSize,
  serialize: _artistSerialize,
  deserialize: _artistDeserialize,
  deserializeProp: _artistDeserializeProp,
  idName: r'id',
  indexes: {
    r'name': IndexSchema(
      id: 879695947855722453,
      name: r'name',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'name',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _artistGetId,
  getLinks: _artistGetLinks,
  attach: _artistAttach,
  version: '3.4.1',
);

int _artistEstimateSize(
  Artist object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.artPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.artistImageUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _artistSerialize(
  Artist object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.artPath);
  writer.writeBool(offsets[1], object.artistImageLocked);
  writer.writeString(offsets[2], object.artistImageUrl);
  writer.writeString(offsets[3], object.name);
}

Artist _artistDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Artist();
  object.artPath = reader.readStringOrNull(offsets[0]);
  object.artistImageLocked = reader.readBool(offsets[1]);
  object.artistImageUrl = reader.readStringOrNull(offsets[2]);
  object.id = id;
  object.name = reader.readString(offsets[3]);
  return object;
}

P _artistDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _artistGetId(Artist object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _artistGetLinks(Artist object) {
  return [];
}

void _artistAttach(IsarCollection<dynamic> col, Id id, Artist object) {
  object.id = id;
}

extension ArtistByIndex on IsarCollection<Artist> {
  Future<Artist?> getByName(String name) {
    return getByIndex(r'name', [name]);
  }

  Artist? getByNameSync(String name) {
    return getByIndexSync(r'name', [name]);
  }

  Future<bool> deleteByName(String name) {
    return deleteByIndex(r'name', [name]);
  }

  bool deleteByNameSync(String name) {
    return deleteByIndexSync(r'name', [name]);
  }

  Future<List<Artist?>> getAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndex(r'name', values);
  }

  List<Artist?> getAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'name', values);
  }

  Future<int> deleteAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'name', values);
  }

  int deleteAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'name', values);
  }

  Future<Id> putByName(Artist object) {
    return putByIndex(r'name', object);
  }

  Id putByNameSync(Artist object, {bool saveLinks = true}) {
    return putByIndexSync(r'name', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByName(List<Artist> objects) {
    return putAllByIndex(r'name', objects);
  }

  List<Id> putAllByNameSync(List<Artist> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'name', objects, saveLinks: saveLinks);
  }
}

extension ArtistQueryWhereSort on QueryBuilder<Artist, Artist, QWhere> {
  QueryBuilder<Artist, Artist, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ArtistQueryWhere on QueryBuilder<Artist, Artist, QWhereClause> {
  QueryBuilder<Artist, Artist, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> nameEqualTo(String name) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'name', value: [name]),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterWhereClause> nameNotEqualTo(String name) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension ArtistQueryFilter on QueryBuilder<Artist, Artist, QFilterCondition> {
  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artPath'),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artPath', value: ''),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageLockedEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artistImageLocked', value: value),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artistImageUrl'),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition>
  artistImageUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artistImageUrl'),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artistImageUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artistImageUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artistImageUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> artistImageUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artistImageUrl', value: ''),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition>
  artistImageUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artistImageUrl', value: ''),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Artist, Artist, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }
}

extension ArtistQueryObject on QueryBuilder<Artist, Artist, QFilterCondition> {}

extension ArtistQueryLinks on QueryBuilder<Artist, Artist, QFilterCondition> {}

extension ArtistQuerySortBy on QueryBuilder<Artist, Artist, QSortBy> {
  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtistImageLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageLocked', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtistImageLockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageLocked', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtistImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageUrl', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByArtistImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageUrl', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension ArtistQuerySortThenBy on QueryBuilder<Artist, Artist, QSortThenBy> {
  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artPath', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtistImageLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageLocked', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtistImageLockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageLocked', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtistImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageUrl', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByArtistImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistImageUrl', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Artist, Artist, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension ArtistQueryWhereDistinct on QueryBuilder<Artist, Artist, QDistinct> {
  QueryBuilder<Artist, Artist, QDistinct> distinctByArtPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Artist, Artist, QDistinct> distinctByArtistImageLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artistImageLocked');
    });
  }

  QueryBuilder<Artist, Artist, QDistinct> distinctByArtistImageUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'artistImageUrl',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<Artist, Artist, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }
}

extension ArtistQueryProperty on QueryBuilder<Artist, Artist, QQueryProperty> {
  QueryBuilder<Artist, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Artist, String?, QQueryOperations> artPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artPath');
    });
  }

  QueryBuilder<Artist, bool, QQueryOperations> artistImageLockedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artistImageLocked');
    });
  }

  QueryBuilder<Artist, String?, QQueryOperations> artistImageUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artistImageUrl');
    });
  }

  QueryBuilder<Artist, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetPlayEventCollection on Isar {
  IsarCollection<PlayEvent> get playEvents => this.collection();
}

const PlayEventSchema = CollectionSchema(
  name: r'PlayEvent',
  id: -5700168701534516268,
  properties: {
    r'album': PropertySchema(id: 0, name: r'album', type: IsarType.string),
    r'artist': PropertySchema(id: 1, name: r'artist', type: IsarType.string),
    r'deviceId': PropertySchema(
      id: 2,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'durationMs': PropertySchema(
      id: 3,
      name: r'durationMs',
      type: IsarType.long,
    ),
    r'genre': PropertySchema(id: 4, name: r'genre', type: IsarType.string),
    r'listenedMs': PropertySchema(
      id: 5,
      name: r'listenedMs',
      type: IsarType.long,
    ),
    r'playedAt': PropertySchema(
      id: 6,
      name: r'playedAt',
      type: IsarType.dateTime,
    ),
    r'songId': PropertySchema(id: 7, name: r'songId', type: IsarType.long),
    r'songPath': PropertySchema(
      id: 8,
      name: r'songPath',
      type: IsarType.string,
    ),
    r'songTitle': PropertySchema(
      id: 9,
      name: r'songTitle',
      type: IsarType.string,
    ),
    r'syncEventKey': PropertySchema(
      id: 10,
      name: r'syncEventKey',
      type: IsarType.string,
    ),
    r'syncSequence': PropertySchema(
      id: 11,
      name: r'syncSequence',
      type: IsarType.long,
    ),
  },

  estimateSize: _playEventEstimateSize,
  serialize: _playEventSerialize,
  deserialize: _playEventDeserialize,
  deserializeProp: _playEventDeserializeProp,
  idName: r'id',
  indexes: {
    r'playedAt': IndexSchema(
      id: -3711549563919110219,
      name: r'playedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'playedAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'deviceId_syncSequence': IndexSchema(
      id: -6089846666669021193,
      name: r'deviceId_syncSequence',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'syncSequence',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _playEventGetId,
  getLinks: _playEventGetLinks,
  attach: _playEventAttach,
  version: '3.4.1',
);

int _playEventEstimateSize(
  PlayEvent object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.album;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.artist;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.deviceId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.genre;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.songPath.length * 3;
  bytesCount += 3 + object.songTitle.length * 3;
  {
    final value = object.syncEventKey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _playEventSerialize(
  PlayEvent object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.album);
  writer.writeString(offsets[1], object.artist);
  writer.writeString(offsets[2], object.deviceId);
  writer.writeLong(offsets[3], object.durationMs);
  writer.writeString(offsets[4], object.genre);
  writer.writeLong(offsets[5], object.listenedMs);
  writer.writeDateTime(offsets[6], object.playedAt);
  writer.writeLong(offsets[7], object.songId);
  writer.writeString(offsets[8], object.songPath);
  writer.writeString(offsets[9], object.songTitle);
  writer.writeString(offsets[10], object.syncEventKey);
  writer.writeLong(offsets[11], object.syncSequence);
}

PlayEvent _playEventDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PlayEvent();
  object.album = reader.readStringOrNull(offsets[0]);
  object.artist = reader.readStringOrNull(offsets[1]);
  object.deviceId = reader.readStringOrNull(offsets[2]);
  object.durationMs = reader.readLongOrNull(offsets[3]);
  object.genre = reader.readStringOrNull(offsets[4]);
  object.id = id;
  object.listenedMs = reader.readLong(offsets[5]);
  object.playedAt = reader.readDateTime(offsets[6]);
  object.songId = reader.readLongOrNull(offsets[7]);
  object.songPath = reader.readString(offsets[8]);
  object.songTitle = reader.readString(offsets[9]);
  object.syncEventKey = reader.readStringOrNull(offsets[10]);
  object.syncSequence = reader.readLongOrNull(offsets[11]);
  return object;
}

P _playEventDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _playEventGetId(PlayEvent object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _playEventGetLinks(PlayEvent object) {
  return [];
}

void _playEventAttach(IsarCollection<dynamic> col, Id id, PlayEvent object) {
  object.id = id;
}

extension PlayEventQueryWhereSort
    on QueryBuilder<PlayEvent, PlayEvent, QWhere> {
  QueryBuilder<PlayEvent, PlayEvent, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhere> anyPlayedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'playedAt'),
      );
    });
  }
}

extension PlayEventQueryWhere
    on QueryBuilder<PlayEvent, PlayEvent, QWhereClause> {
  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> playedAtEqualTo(
    DateTime playedAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'playedAt', value: [playedAt]),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> playedAtNotEqualTo(
    DateTime playedAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playedAt',
                lower: [],
                upper: [playedAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playedAt',
                lower: [playedAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playedAt',
                lower: [playedAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playedAt',
                lower: [],
                upper: [playedAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> playedAtGreaterThan(
    DateTime playedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'playedAt',
          lower: [playedAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> playedAtLessThan(
    DateTime playedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'playedAt',
          lower: [],
          upper: [playedAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause> playedAtBetween(
    DateTime lowerPlayedAt,
    DateTime upperPlayedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'playedAt',
          lower: [lowerPlayedAt],
          includeLower: includeLower,
          upper: [upperPlayedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdIsNullAnySyncSequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_syncSequence',
          value: [null],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdIsNotNullAnySyncSequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_syncSequence',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToAnySyncSequence(String? deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_syncSequence',
          value: [deviceId],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdNotEqualToAnySyncSequence(String? deviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceIsNull(String? deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_syncSequence',
          value: [deviceId, null],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceIsNotNull(String? deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_syncSequence',
          lower: [deviceId, null],
          includeLower: false,
          upper: [deviceId],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdSyncSequenceEqualTo(String? deviceId, int? syncSequence) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_syncSequence',
          value: [deviceId, syncSequence],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceNotEqualTo(String? deviceId, int? syncSequence) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId],
                upper: [deviceId, syncSequence],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId, syncSequence],
                includeLower: false,
                upper: [deviceId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId, syncSequence],
                includeLower: false,
                upper: [deviceId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_syncSequence',
                lower: [deviceId],
                upper: [deviceId, syncSequence],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceGreaterThan(
    String? deviceId,
    int? syncSequence, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_syncSequence',
          lower: [deviceId, syncSequence],
          includeLower: include,
          upper: [deviceId],
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceLessThan(
    String? deviceId,
    int? syncSequence, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_syncSequence',
          lower: [deviceId],
          upper: [deviceId, syncSequence],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterWhereClause>
  deviceIdEqualToSyncSequenceBetween(
    String? deviceId,
    int? lowerSyncSequence,
    int? upperSyncSequence, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_syncSequence',
          lower: [deviceId, lowerSyncSequence],
          includeLower: includeLower,
          upper: [deviceId, upperSyncSequence],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PlayEventQueryFilter
    on QueryBuilder<PlayEvent, PlayEvent, QFilterCondition> {
  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'album'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'album'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'album',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'album',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'album',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'album', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> albumIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'album', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artist'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artist',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'artist',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'artist',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> artistIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'artist', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'deviceId'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  deviceIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'deviceId'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'deviceId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'deviceId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> durationMsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'durationMs'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  durationMsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'durationMs'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> durationMsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'durationMs', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  durationMsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'durationMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> durationMsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'durationMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> durationMsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'durationMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'genre'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'genre'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'genre',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'genre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'genre',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'genre', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> genreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'genre', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> listenedMsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'listenedMs', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  listenedMsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'listenedMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> listenedMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'listenedMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> listenedMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'listenedMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> playedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playedAt', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> playedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> playedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> playedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'songId'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'songId'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'songId', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'songId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'songId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'songId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'songPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'songPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'songPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'songPath', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  songPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'songPath', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  songTitleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'songTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'songTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'songTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> songTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'songTitle', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  songTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'songTitle', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'syncEventKey'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'syncEventKey'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> syncEventKeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> syncEventKeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'syncEventKey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'syncEventKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> syncEventKeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'syncEventKey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'syncEventKey', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncEventKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'syncEventKey', value: ''),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncSequenceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'syncSequence'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncSequenceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'syncSequence'),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> syncSequenceEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'syncSequence', value: value),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncSequenceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'syncSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition>
  syncSequenceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'syncSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterFilterCondition> syncSequenceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'syncSequence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PlayEventQueryObject
    on QueryBuilder<PlayEvent, PlayEvent, QFilterCondition> {}

extension PlayEventQueryLinks
    on QueryBuilder<PlayEvent, PlayEvent, QFilterCondition> {}

extension PlayEventQuerySortBy on QueryBuilder<PlayEvent, PlayEvent, QSortBy> {
  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationMs', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByDurationMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationMs', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByGenre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByGenreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'listenedMs', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByListenedMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'listenedMs', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByPlayedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playedAt', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortByPlayedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playedAt', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songId', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songId', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songPath', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songPath', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songTitle', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySongTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songTitle', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySyncEventKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncEventKey', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySyncEventKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncEventKey', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySyncSequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncSequence', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> sortBySyncSequenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncSequence', Sort.desc);
    });
  }
}

extension PlayEventQuerySortThenBy
    on QueryBuilder<PlayEvent, PlayEvent, QSortThenBy> {
  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'album', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artist', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationMs', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByDurationMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationMs', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByGenre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByGenreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genre', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'listenedMs', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByListenedMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'listenedMs', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByPlayedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playedAt', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenByPlayedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playedAt', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songId', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songId', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songPath', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songPath', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songTitle', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySongTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songTitle', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySyncEventKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncEventKey', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySyncEventKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncEventKey', Sort.desc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySyncSequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncSequence', Sort.asc);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QAfterSortBy> thenBySyncSequenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncSequence', Sort.desc);
    });
  }
}

extension PlayEventQueryWhereDistinct
    on QueryBuilder<PlayEvent, PlayEvent, QDistinct> {
  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByAlbum({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'album', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByArtist({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artist', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByDeviceId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'durationMs');
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByGenre({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'genre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByListenedMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'listenedMs');
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctByPlayedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playedAt');
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctBySongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'songId');
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctBySongPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'songPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctBySongTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'songTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctBySyncEventKey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncEventKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PlayEvent, PlayEvent, QDistinct> distinctBySyncSequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncSequence');
    });
  }
}

extension PlayEventQueryProperty
    on QueryBuilder<PlayEvent, PlayEvent, QQueryProperty> {
  QueryBuilder<PlayEvent, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PlayEvent, String?, QQueryOperations> albumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'album');
    });
  }

  QueryBuilder<PlayEvent, String?, QQueryOperations> artistProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artist');
    });
  }

  QueryBuilder<PlayEvent, String?, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<PlayEvent, int?, QQueryOperations> durationMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'durationMs');
    });
  }

  QueryBuilder<PlayEvent, String?, QQueryOperations> genreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'genre');
    });
  }

  QueryBuilder<PlayEvent, int, QQueryOperations> listenedMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'listenedMs');
    });
  }

  QueryBuilder<PlayEvent, DateTime, QQueryOperations> playedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playedAt');
    });
  }

  QueryBuilder<PlayEvent, int?, QQueryOperations> songIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'songId');
    });
  }

  QueryBuilder<PlayEvent, String, QQueryOperations> songPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'songPath');
    });
  }

  QueryBuilder<PlayEvent, String, QQueryOperations> songTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'songTitle');
    });
  }

  QueryBuilder<PlayEvent, String?, QQueryOperations> syncEventKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncEventKey');
    });
  }

  QueryBuilder<PlayEvent, int?, QQueryOperations> syncSequenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncSequence');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetAnalyticsSyncKeyCollection on Isar {
  IsarCollection<AnalyticsSyncKey> get analyticsSyncKeys => this.collection();
}

const AnalyticsSyncKeySchema = CollectionSchema(
  name: r'AnalyticsSyncKey',
  id: 1558433835701653084,
  properties: {
    r'deviceId': PropertySchema(
      id: 0,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'key': PropertySchema(id: 1, name: r'key', type: IsarType.string),
    r'sequence': PropertySchema(id: 2, name: r'sequence', type: IsarType.long),
  },

  estimateSize: _analyticsSyncKeyEstimateSize,
  serialize: _analyticsSyncKeySerialize,
  deserialize: _analyticsSyncKeyDeserialize,
  deserializeProp: _analyticsSyncKeyDeserializeProp,
  idName: r'id',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'deviceId_sequence': IndexSchema(
      id: -2762583401250823454,
      name: r'deviceId_sequence',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'sequence',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _analyticsSyncKeyGetId,
  getLinks: _analyticsSyncKeyGetLinks,
  attach: _analyticsSyncKeyAttach,
  version: '3.4.1',
);

int _analyticsSyncKeyEstimateSize(
  AnalyticsSyncKey object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deviceId.length * 3;
  bytesCount += 3 + object.key.length * 3;
  return bytesCount;
}

void _analyticsSyncKeySerialize(
  AnalyticsSyncKey object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.deviceId);
  writer.writeString(offsets[1], object.key);
  writer.writeLong(offsets[2], object.sequence);
}

AnalyticsSyncKey _analyticsSyncKeyDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AnalyticsSyncKey();
  object.deviceId = reader.readString(offsets[0]);
  object.id = id;
  object.key = reader.readString(offsets[1]);
  object.sequence = reader.readLong(offsets[2]);
  return object;
}

P _analyticsSyncKeyDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _analyticsSyncKeyGetId(AnalyticsSyncKey object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _analyticsSyncKeyGetLinks(AnalyticsSyncKey object) {
  return [];
}

void _analyticsSyncKeyAttach(
  IsarCollection<dynamic> col,
  Id id,
  AnalyticsSyncKey object,
) {
  object.id = id;
}

extension AnalyticsSyncKeyByIndex on IsarCollection<AnalyticsSyncKey> {
  Future<AnalyticsSyncKey?> getByKey(String key) {
    return getByIndex(r'key', [key]);
  }

  AnalyticsSyncKey? getByKeySync(String key) {
    return getByIndexSync(r'key', [key]);
  }

  Future<bool> deleteByKey(String key) {
    return deleteByIndex(r'key', [key]);
  }

  bool deleteByKeySync(String key) {
    return deleteByIndexSync(r'key', [key]);
  }

  Future<List<AnalyticsSyncKey?>> getAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndex(r'key', values);
  }

  List<AnalyticsSyncKey?> getAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'key', values);
  }

  Future<int> deleteAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'key', values);
  }

  int deleteAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'key', values);
  }

  Future<Id> putByKey(AnalyticsSyncKey object) {
    return putByIndex(r'key', object);
  }

  Id putByKeySync(AnalyticsSyncKey object, {bool saveLinks = true}) {
    return putByIndexSync(r'key', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKey(List<AnalyticsSyncKey> objects) {
    return putAllByIndex(r'key', objects);
  }

  List<Id> putAllByKeySync(
    List<AnalyticsSyncKey> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'key', objects, saveLinks: saveLinks);
  }
}

extension AnalyticsSyncKeyQueryWhereSort
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QWhere> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AnalyticsSyncKeyQueryWhere
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QWhereClause> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  keyEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'key', value: [key]),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  keyNotEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdEqualToAnySequence(String deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_sequence',
          value: [deviceId],
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdNotEqualToAnySequence(String deviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdSequenceEqualTo(String deviceId, int sequence) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'deviceId_sequence',
          value: [deviceId, sequence],
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdEqualToSequenceNotEqualTo(String deviceId, int sequence) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId],
                upper: [deviceId, sequence],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId, sequence],
                includeLower: false,
                upper: [deviceId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId, sequence],
                includeLower: false,
                upper: [deviceId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId_sequence',
                lower: [deviceId],
                upper: [deviceId, sequence],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdEqualToSequenceGreaterThan(
    String deviceId,
    int sequence, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_sequence',
          lower: [deviceId, sequence],
          includeLower: include,
          upper: [deviceId],
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdEqualToSequenceLessThan(
    String deviceId,
    int sequence, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_sequence',
          lower: [deviceId],
          upper: [deviceId, sequence],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterWhereClause>
  deviceIdEqualToSequenceBetween(
    String deviceId,
    int lowerSequence,
    int upperSequence, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'deviceId_sequence',
          lower: [deviceId, lowerSequence],
          includeLower: includeLower,
          upper: [deviceId, upperSequence],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AnalyticsSyncKeyQueryFilter
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QFilterCondition> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'deviceId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'deviceId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'key',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  sequenceEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sequence', value: value),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  sequenceGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  sequenceLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterFilterCondition>
  sequenceBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sequence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AnalyticsSyncKeyQueryObject
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QFilterCondition> {}

extension AnalyticsSyncKeyQueryLinks
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QFilterCondition> {}

extension AnalyticsSyncKeyQuerySortBy
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QSortBy> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  sortBySequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequence', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  sortBySequenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequence', Sort.desc);
    });
  }
}

extension AnalyticsSyncKeyQuerySortThenBy
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QSortThenBy> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenBySequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequence', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QAfterSortBy>
  thenBySequenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequence', Sort.desc);
    });
  }
}

extension AnalyticsSyncKeyQueryWhereDistinct
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QDistinct> {
  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QDistinct>
  distinctByDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QDistinct> distinctByKey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QDistinct>
  distinctBySequence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sequence');
    });
  }
}

extension AnalyticsSyncKeyQueryProperty
    on QueryBuilder<AnalyticsSyncKey, AnalyticsSyncKey, QQueryProperty> {
  QueryBuilder<AnalyticsSyncKey, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AnalyticsSyncKey, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<AnalyticsSyncKey, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<AnalyticsSyncKey, int, QQueryOperations> sequenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sequence');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetAnalyticsSyncCursorCollection on Isar {
  IsarCollection<AnalyticsSyncCursor> get analyticsSyncCursors =>
      this.collection();
}

const AnalyticsSyncCursorSchema = CollectionSchema(
  name: r'AnalyticsSyncCursor',
  id: 6082653453477931955,
  properties: {
    r'cursor': PropertySchema(id: 0, name: r'cursor', type: IsarType.long),
    r'peerDeviceId': PropertySchema(
      id: 1,
      name: r'peerDeviceId',
      type: IsarType.string,
    ),
  },

  estimateSize: _analyticsSyncCursorEstimateSize,
  serialize: _analyticsSyncCursorSerialize,
  deserialize: _analyticsSyncCursorDeserialize,
  deserializeProp: _analyticsSyncCursorDeserializeProp,
  idName: r'id',
  indexes: {
    r'peerDeviceId': IndexSchema(
      id: -6226856260251651803,
      name: r'peerDeviceId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'peerDeviceId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _analyticsSyncCursorGetId,
  getLinks: _analyticsSyncCursorGetLinks,
  attach: _analyticsSyncCursorAttach,
  version: '3.4.1',
);

int _analyticsSyncCursorEstimateSize(
  AnalyticsSyncCursor object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.peerDeviceId.length * 3;
  return bytesCount;
}

void _analyticsSyncCursorSerialize(
  AnalyticsSyncCursor object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.cursor);
  writer.writeString(offsets[1], object.peerDeviceId);
}

AnalyticsSyncCursor _analyticsSyncCursorDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AnalyticsSyncCursor();
  object.cursor = reader.readLong(offsets[0]);
  object.id = id;
  object.peerDeviceId = reader.readString(offsets[1]);
  return object;
}

P _analyticsSyncCursorDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _analyticsSyncCursorGetId(AnalyticsSyncCursor object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _analyticsSyncCursorGetLinks(
  AnalyticsSyncCursor object,
) {
  return [];
}

void _analyticsSyncCursorAttach(
  IsarCollection<dynamic> col,
  Id id,
  AnalyticsSyncCursor object,
) {
  object.id = id;
}

extension AnalyticsSyncCursorByIndex on IsarCollection<AnalyticsSyncCursor> {
  Future<AnalyticsSyncCursor?> getByPeerDeviceId(String peerDeviceId) {
    return getByIndex(r'peerDeviceId', [peerDeviceId]);
  }

  AnalyticsSyncCursor? getByPeerDeviceIdSync(String peerDeviceId) {
    return getByIndexSync(r'peerDeviceId', [peerDeviceId]);
  }

  Future<bool> deleteByPeerDeviceId(String peerDeviceId) {
    return deleteByIndex(r'peerDeviceId', [peerDeviceId]);
  }

  bool deleteByPeerDeviceIdSync(String peerDeviceId) {
    return deleteByIndexSync(r'peerDeviceId', [peerDeviceId]);
  }

  Future<List<AnalyticsSyncCursor?>> getAllByPeerDeviceId(
    List<String> peerDeviceIdValues,
  ) {
    final values = peerDeviceIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'peerDeviceId', values);
  }

  List<AnalyticsSyncCursor?> getAllByPeerDeviceIdSync(
    List<String> peerDeviceIdValues,
  ) {
    final values = peerDeviceIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'peerDeviceId', values);
  }

  Future<int> deleteAllByPeerDeviceId(List<String> peerDeviceIdValues) {
    final values = peerDeviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'peerDeviceId', values);
  }

  int deleteAllByPeerDeviceIdSync(List<String> peerDeviceIdValues) {
    final values = peerDeviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'peerDeviceId', values);
  }

  Future<Id> putByPeerDeviceId(AnalyticsSyncCursor object) {
    return putByIndex(r'peerDeviceId', object);
  }

  Id putByPeerDeviceIdSync(
    AnalyticsSyncCursor object, {
    bool saveLinks = true,
  }) {
    return putByIndexSync(r'peerDeviceId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByPeerDeviceId(List<AnalyticsSyncCursor> objects) {
    return putAllByIndex(r'peerDeviceId', objects);
  }

  List<Id> putAllByPeerDeviceIdSync(
    List<AnalyticsSyncCursor> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'peerDeviceId', objects, saveLinks: saveLinks);
  }
}

extension AnalyticsSyncCursorQueryWhereSort
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QWhere> {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AnalyticsSyncCursorQueryWhere
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QWhereClause> {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  peerDeviceIdEqualTo(String peerDeviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'peerDeviceId',
          value: [peerDeviceId],
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterWhereClause>
  peerDeviceIdNotEqualTo(String peerDeviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerDeviceId',
                lower: [],
                upper: [peerDeviceId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerDeviceId',
                lower: [peerDeviceId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerDeviceId',
                lower: [peerDeviceId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerDeviceId',
                lower: [],
                upper: [peerDeviceId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension AnalyticsSyncCursorQueryFilter
    on
        QueryBuilder<
          AnalyticsSyncCursor,
          AnalyticsSyncCursor,
          QFilterCondition
        > {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  cursorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cursor', value: value),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  cursorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cursor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  cursorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cursor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  cursorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cursor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'peerDeviceId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'peerDeviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'peerDeviceId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'peerDeviceId', value: ''),
      );
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterFilterCondition>
  peerDeviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'peerDeviceId', value: ''),
      );
    });
  }
}

extension AnalyticsSyncCursorQueryObject
    on
        QueryBuilder<
          AnalyticsSyncCursor,
          AnalyticsSyncCursor,
          QFilterCondition
        > {}

extension AnalyticsSyncCursorQueryLinks
    on
        QueryBuilder<
          AnalyticsSyncCursor,
          AnalyticsSyncCursor,
          QFilterCondition
        > {}

extension AnalyticsSyncCursorQuerySortBy
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QSortBy> {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  sortByCursor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cursor', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  sortByCursorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cursor', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  sortByPeerDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  sortByPeerDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.desc);
    });
  }
}

extension AnalyticsSyncCursorQuerySortThenBy
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QSortThenBy> {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenByCursor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cursor', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenByCursorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cursor', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenByPeerDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.asc);
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QAfterSortBy>
  thenByPeerDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.desc);
    });
  }
}

extension AnalyticsSyncCursorQueryWhereDistinct
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QDistinct> {
  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QDistinct>
  distinctByCursor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cursor');
    });
  }

  QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QDistinct>
  distinctByPeerDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'peerDeviceId', caseSensitive: caseSensitive);
    });
  }
}

extension AnalyticsSyncCursorQueryProperty
    on QueryBuilder<AnalyticsSyncCursor, AnalyticsSyncCursor, QQueryProperty> {
  QueryBuilder<AnalyticsSyncCursor, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AnalyticsSyncCursor, int, QQueryOperations> cursorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cursor');
    });
  }

  QueryBuilder<AnalyticsSyncCursor, String, QQueryOperations>
  peerDeviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'peerDeviceId');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetPlaylistCollection on Isar {
  IsarCollection<Playlist> get playlists => this.collection();
}

const PlaylistSchema = CollectionSchema(
  name: r'Playlist',
  id: 4190497698144499986,
  properties: {
    r'coverPath': PropertySchema(
      id: 0,
      name: r'coverPath',
      type: IsarType.string,
    ),
    r'dateCreated': PropertySchema(
      id: 1,
      name: r'dateCreated',
      type: IsarType.dateTime,
    ),
    r'dateModified': PropertySchema(
      id: 2,
      name: r'dateModified',
      type: IsarType.dateTime,
    ),
    r'lastPlayed': PropertySchema(
      id: 3,
      name: r'lastPlayed',
      type: IsarType.dateTime,
    ),
    r'name': PropertySchema(id: 4, name: r'name', type: IsarType.string),
    r'songPaths': PropertySchema(
      id: 5,
      name: r'songPaths',
      type: IsarType.stringList,
    ),
  },

  estimateSize: _playlistEstimateSize,
  serialize: _playlistSerialize,
  deserialize: _playlistDeserialize,
  deserializeProp: _playlistDeserializeProp,
  idName: r'id',
  indexes: {
    r'name': IndexSchema(
      id: 879695947855722453,
      name: r'name',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'name',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _playlistGetId,
  getLinks: _playlistGetLinks,
  attach: _playlistAttach,
  version: '3.4.1',
);

int _playlistEstimateSize(
  Playlist object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.coverPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.songPaths.length * 3;
  {
    for (var i = 0; i < object.songPaths.length; i++) {
      final value = object.songPaths[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _playlistSerialize(
  Playlist object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.coverPath);
  writer.writeDateTime(offsets[1], object.dateCreated);
  writer.writeDateTime(offsets[2], object.dateModified);
  writer.writeDateTime(offsets[3], object.lastPlayed);
  writer.writeString(offsets[4], object.name);
  writer.writeStringList(offsets[5], object.songPaths);
}

Playlist _playlistDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Playlist();
  object.coverPath = reader.readStringOrNull(offsets[0]);
  object.dateCreated = reader.readDateTime(offsets[1]);
  object.dateModified = reader.readDateTime(offsets[2]);
  object.id = id;
  object.lastPlayed = reader.readDateTimeOrNull(offsets[3]);
  object.name = reader.readString(offsets[4]);
  object.songPaths = reader.readStringList(offsets[5]) ?? [];
  return object;
}

P _playlistDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readStringList(offset) ?? []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _playlistGetId(Playlist object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _playlistGetLinks(Playlist object) {
  return [];
}

void _playlistAttach(IsarCollection<dynamic> col, Id id, Playlist object) {
  object.id = id;
}

extension PlaylistByIndex on IsarCollection<Playlist> {
  Future<Playlist?> getByName(String name) {
    return getByIndex(r'name', [name]);
  }

  Playlist? getByNameSync(String name) {
    return getByIndexSync(r'name', [name]);
  }

  Future<bool> deleteByName(String name) {
    return deleteByIndex(r'name', [name]);
  }

  bool deleteByNameSync(String name) {
    return deleteByIndexSync(r'name', [name]);
  }

  Future<List<Playlist?>> getAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndex(r'name', values);
  }

  List<Playlist?> getAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'name', values);
  }

  Future<int> deleteAllByName(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'name', values);
  }

  int deleteAllByNameSync(List<String> nameValues) {
    final values = nameValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'name', values);
  }

  Future<Id> putByName(Playlist object) {
    return putByIndex(r'name', object);
  }

  Id putByNameSync(Playlist object, {bool saveLinks = true}) {
    return putByIndexSync(r'name', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByName(List<Playlist> objects) {
    return putAllByIndex(r'name', objects);
  }

  List<Id> putAllByNameSync(List<Playlist> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'name', objects, saveLinks: saveLinks);
  }
}

extension PlaylistQueryWhereSort on QueryBuilder<Playlist, Playlist, QWhere> {
  QueryBuilder<Playlist, Playlist, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PlaylistQueryWhere on QueryBuilder<Playlist, Playlist, QWhereClause> {
  QueryBuilder<Playlist, Playlist, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> nameEqualTo(String name) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'name', value: [name]),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterWhereClause> nameNotEqualTo(
    String name,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [name],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'name',
                lower: [],
                upper: [name],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension PlaylistQueryFilter
    on QueryBuilder<Playlist, Playlist, QFilterCondition> {
  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'coverPath'),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'coverPath'),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'coverPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'coverPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'coverPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> coverPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'coverPath', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  coverPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'coverPath', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateCreatedEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dateCreated', value: value),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  dateCreatedGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dateCreated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateCreatedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dateCreated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateCreatedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dateCreated',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateModifiedEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dateModified', value: value),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  dateModifiedGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dateModified',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateModifiedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dateModified',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> dateModifiedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dateModified',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> lastPlayedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastPlayed'),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  lastPlayedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPlayed'),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> lastPlayedEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPlayed', value: value),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> lastPlayedGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPlayed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> lastPlayedLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPlayed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> lastPlayedBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPlayed',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'songPaths',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'songPaths',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'songPaths',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'songPaths', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'songPaths', value: ''),
      );
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'songPaths', length, true, length, true);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition> songPathsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'songPaths', 0, true, 0, true);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'songPaths', 0, false, 999999, true);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'songPaths', 0, true, length, include);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'songPaths', length, include, 999999, true);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterFilterCondition>
  songPathsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'songPaths',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension PlaylistQueryObject
    on QueryBuilder<Playlist, Playlist, QFilterCondition> {}

extension PlaylistQueryLinks
    on QueryBuilder<Playlist, Playlist, QFilterCondition> {}

extension PlaylistQuerySortBy on QueryBuilder<Playlist, Playlist, QSortBy> {
  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByCoverPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coverPath', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByCoverPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coverPath', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByDateCreated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreated', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByDateCreatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreated', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByDateModified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateModified', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByDateModifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateModified', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByLastPlayedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension PlaylistQuerySortThenBy
    on QueryBuilder<Playlist, Playlist, QSortThenBy> {
  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByCoverPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coverPath', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByCoverPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coverPath', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByDateCreated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreated', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByDateCreatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreated', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByDateModified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateModified', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByDateModifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateModified', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByLastPlayedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayed', Sort.desc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Playlist, Playlist, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension PlaylistQueryWhereDistinct
    on QueryBuilder<Playlist, Playlist, QDistinct> {
  QueryBuilder<Playlist, Playlist, QDistinct> distinctByCoverPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coverPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Playlist, Playlist, QDistinct> distinctByDateCreated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateCreated');
    });
  }

  QueryBuilder<Playlist, Playlist, QDistinct> distinctByDateModified() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateModified');
    });
  }

  QueryBuilder<Playlist, Playlist, QDistinct> distinctByLastPlayed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPlayed');
    });
  }

  QueryBuilder<Playlist, Playlist, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Playlist, Playlist, QDistinct> distinctBySongPaths() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'songPaths');
    });
  }
}

extension PlaylistQueryProperty
    on QueryBuilder<Playlist, Playlist, QQueryProperty> {
  QueryBuilder<Playlist, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Playlist, String?, QQueryOperations> coverPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coverPath');
    });
  }

  QueryBuilder<Playlist, DateTime, QQueryOperations> dateCreatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateCreated');
    });
  }

  QueryBuilder<Playlist, DateTime, QQueryOperations> dateModifiedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateModified');
    });
  }

  QueryBuilder<Playlist, DateTime?, QQueryOperations> lastPlayedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPlayed');
    });
  }

  QueryBuilder<Playlist, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Playlist, List<String>, QQueryOperations> songPathsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'songPaths');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetAppSettingsCollection on Isar {
  IsarCollection<AppSettings> get appSettings => this.collection();
}

const AppSettingsSchema = CollectionSchema(
  name: r'AppSettings',
  id: -5633561779022347008,
  properties: {
    r'accentColor': PropertySchema(
      id: 0,
      name: r'accentColor',
      type: IsarType.long,
    ),
    r'accentVibrancy': PropertySchema(
      id: 1,
      name: r'accentVibrancy',
      type: IsarType.double,
    ),
    r'activeLyricsFontWeightDelta': PropertySchema(
      id: 2,
      name: r'activeLyricsFontWeightDelta',
      type: IsarType.long,
    ),
    r'activeLyricsIntensity': PropertySchema(
      id: 3,
      name: r'activeLyricsIntensity',
      type: IsarType.double,
    ),
    r'activeLyricsIntensityDefaultMigrated': PropertySchema(
      id: 4,
      name: r'activeLyricsIntensityDefaultMigrated',
      type: IsarType.bool,
    ),
    r'albumSortOptionIndex': PropertySchema(
      id: 5,
      name: r'albumSortOptionIndex',
      type: IsarType.long,
    ),
    r'alwaysBlurSheets': PropertySchema(
      id: 6,
      name: r'alwaysBlurSheets',
      type: IsarType.bool,
    ),
    r'ambientColorBackground': PropertySchema(
      id: 7,
      name: r'ambientColorBackground',
      type: IsarType.bool,
    ),
    r'animateBackgroundGradient': PropertySchema(
      id: 8,
      name: r'animateBackgroundGradient',
      type: IsarType.bool,
    ),
    r'animatePlayerGradient': PropertySchema(
      id: 9,
      name: r'animatePlayerGradient',
      type: IsarType.bool,
    ),
    r'appBlurStylePref': PropertySchema(
      id: 10,
      name: r'appBlurStylePref',
      type: IsarType.string,
    ),
    r'artistGroupByAlbum': PropertySchema(
      id: 11,
      name: r'artistGroupByAlbum',
      type: IsarType.bool,
    ),
    r'artistSortOptionIndex': PropertySchema(
      id: 12,
      name: r'artistSortOptionIndex',
      type: IsarType.long,
    ),
    r'artworkVisualizer': PropertySchema(
      id: 13,
      name: r'artworkVisualizer',
      type: IsarType.long,
    ),
    r'artworkVisualizerColors': PropertySchema(
      id: 14,
      name: r'artworkVisualizerColors',
      type: IsarType.long,
    ),
    r'artworkVisualizerIntensity': PropertySchema(
      id: 15,
      name: r'artworkVisualizerIntensity',
      type: IsarType.long,
    ),
    r'artworkVisualizerSyncMs': PropertySchema(
      id: 16,
      name: r'artworkVisualizerSyncMs',
      type: IsarType.long,
    ),
    r'audioBackCacheSizeMB': PropertySchema(
      id: 17,
      name: r'audioBackCacheSizeMB',
      type: IsarType.long,
    ),
    r'audioCacheSecs': PropertySchema(
      id: 18,
      name: r'audioCacheSecs',
      type: IsarType.long,
    ),
    r'audioCacheSizeMB': PropertySchema(
      id: 19,
      name: r'audioCacheSizeMB',
      type: IsarType.long,
    ),
    r'audioFocus': PropertySchema(
      id: 20,
      name: r'audioFocus',
      type: IsarType.bool,
    ),
    r'audioFocusReleaseOnPause': PropertySchema(
      id: 21,
      name: r'audioFocusReleaseOnPause',
      type: IsarType.bool,
    ),
    r'audioFocusRequestOnPlay': PropertySchema(
      id: 22,
      name: r'audioFocusRequestOnPlay',
      type: IsarType.bool,
    ),
    r'audioFocusRestartOnGain': PropertySchema(
      id: 23,
      name: r'audioFocusRestartOnGain',
      type: IsarType.bool,
    ),
    r'audioFocusStopOnOtherSession': PropertySchema(
      id: 24,
      name: r'audioFocusStopOnOtherSession',
      type: IsarType.bool,
    ),
    r'autoLyricsFallback': PropertySchema(
      id: 25,
      name: r'autoLyricsFallback',
      type: IsarType.bool,
    ),
    r'avatarDynamicColor': PropertySchema(
      id: 26,
      name: r'avatarDynamicColor',
      type: IsarType.bool,
    ),
    r'bgBrightness': PropertySchema(
      id: 27,
      name: r'bgBrightness',
      type: IsarType.double,
    ),
    r'bgOpacity': PropertySchema(
      id: 28,
      name: r'bgOpacity',
      type: IsarType.double,
    ),
    r'blurMusicBarPref': PropertySchema(
      id: 29,
      name: r'blurMusicBarPref',
      type: IsarType.bool,
    ),
    r'blurNavbar': PropertySchema(
      id: 30,
      name: r'blurNavbar',
      type: IsarType.bool,
    ),
    r'blurredArtworkForLyrics': PropertySchema(
      id: 31,
      name: r'blurredArtworkForLyrics',
      type: IsarType.bool,
    ),
    r'cardAccentBackground': PropertySchema(
      id: 32,
      name: r'cardAccentBackground',
      type: IsarType.bool,
    ),
    r'cardAccentColors': PropertySchema(
      id: 33,
      name: r'cardAccentColors',
      type: IsarType.bool,
    ),
    r'cardBlackBackground': PropertySchema(
      id: 34,
      name: r'cardBlackBackground',
      type: IsarType.bool,
    ),
    r'collectionSortOptionIndex': PropertySchema(
      id: 35,
      name: r'collectionSortOptionIndex',
      type: IsarType.long,
    ),
    r'customBackgroundImagePath': PropertySchema(
      id: 36,
      name: r'customBackgroundImagePath',
      type: IsarType.string,
    ),
    r'customFontFamily': PropertySchema(
      id: 37,
      name: r'customFontFamily',
      type: IsarType.string,
    ),
    r'customFontFamilyLyrics': PropertySchema(
      id: 38,
      name: r'customFontFamilyLyrics',
      type: IsarType.string,
    ),
    r'customFontWeight': PropertySchema(
      id: 39,
      name: r'customFontWeight',
      type: IsarType.long,
    ),
    r'customFontWeightDelta': PropertySchema(
      id: 40,
      name: r'customFontWeightDelta',
      type: IsarType.long,
    ),
    r'customFontWeightLyrics': PropertySchema(
      id: 41,
      name: r'customFontWeightLyrics',
      type: IsarType.string,
    ),
    r'customFontWeightLyricsDelta': PropertySchema(
      id: 42,
      name: r'customFontWeightLyricsDelta',
      type: IsarType.long,
    ),
    r'darkTheme': PropertySchema(
      id: 43,
      name: r'darkTheme',
      type: IsarType.bool,
    ),
    r'desktopBackgroundDarkness': PropertySchema(
      id: 44,
      name: r'desktopBackgroundDarkness',
      type: IsarType.double,
    ),
    r'desktopSidebarNav': PropertySchema(
      id: 45,
      name: r'desktopSidebarNav',
      type: IsarType.bool,
    ),
    r'desktopUiScale': PropertySchema(
      id: 46,
      name: r'desktopUiScale',
      type: IsarType.double,
    ),
    r'disableAnimatedDuration': PropertySchema(
      id: 47,
      name: r'disableAnimatedDuration',
      type: IsarType.bool,
    ),
    r'disableBlur': PropertySchema(
      id: 48,
      name: r'disableBlur',
      type: IsarType.bool,
    ),
    r'disableHaptics': PropertySchema(
      id: 49,
      name: r'disableHaptics',
      type: IsarType.bool,
    ),
    r'disableSquiggle': PropertySchema(
      id: 50,
      name: r'disableSquiggle',
      type: IsarType.bool,
    ),
    r'downloadArtwork': PropertySchema(
      id: 51,
      name: r'downloadArtwork',
      type: IsarType.bool,
    ),
    r'dynamicAccentColor': PropertySchema(
      id: 52,
      name: r'dynamicAccentColor',
      type: IsarType.bool,
    ),
    r'dynamicColorActiveLyrics': PropertySchema(
      id: 53,
      name: r'dynamicColorActiveLyrics',
      type: IsarType.bool,
    ),
    r'dynamicLyrics': PropertySchema(
      id: 54,
      name: r'dynamicLyrics',
      type: IsarType.bool,
    ),
    r'enableAudioCache': PropertySchema(
      id: 55,
      name: r'enableAudioCache',
      type: IsarType.bool,
    ),
    r'enableDynamicTheming': PropertySchema(
      id: 56,
      name: r'enableDynamicTheming',
      type: IsarType.bool,
    ),
    r'enableInternet': PropertySchema(
      id: 57,
      name: r'enableInternet',
      type: IsarType.bool,
    ),
    r'enableLyricsGradient': PropertySchema(
      id: 58,
      name: r'enableLyricsGradient',
      type: IsarType.bool,
    ),
    r'enablePlayerGradient': PropertySchema(
      id: 59,
      name: r'enablePlayerGradient',
      type: IsarType.bool,
    ),
    r'enableSlideGesture': PropertySchema(
      id: 60,
      name: r'enableSlideGesture',
      type: IsarType.bool,
    ),
    r'equalizerEnabled': PropertySchema(
      id: 61,
      name: r'equalizerEnabled',
      type: IsarType.bool,
    ),
    r'equalizerGlobalMode': PropertySchema(
      id: 62,
      name: r'equalizerGlobalMode',
      type: IsarType.bool,
    ),
    r'exclusiveHardwareMode': PropertySchema(
      id: 63,
      name: r'exclusiveHardwareMode',
      type: IsarType.bool,
    ),
    r'fadePlayPauseStop': PropertySchema(
      id: 64,
      name: r'fadePlayPauseStop',
      type: IsarType.bool,
    ),
    r'firstTimeEqualizer': PropertySchema(
      id: 65,
      name: r'firstTimeEqualizer',
      type: IsarType.bool,
    ),
    r'forceHighRefreshRate': PropertySchema(
      id: 66,
      name: r'forceHighRefreshRate',
      type: IsarType.bool,
    ),
    r'frostedMusicBarPref': PropertySchema(
      id: 67,
      name: r'frostedMusicBarPref',
      type: IsarType.bool,
    ),
    r'frostedNavbar': PropertySchema(
      id: 68,
      name: r'frostedNavbar',
      type: IsarType.bool,
    ),
    r'fullAccentColors': PropertySchema(
      id: 69,
      name: r'fullAccentColors',
      type: IsarType.bool,
    ),
    r'genreSortOptionIndex': PropertySchema(
      id: 70,
      name: r'genreSortOptionIndex',
      type: IsarType.long,
    ),
    r'globalEqualizerGains': PropertySchema(
      id: 71,
      name: r'globalEqualizerGains',
      type: IsarType.doubleList,
    ),
    r'hapticStrength': PropertySchema(
      id: 72,
      name: r'hapticStrength',
      type: IsarType.long,
    ),
    r'headerBlurIntensity': PropertySchema(
      id: 73,
      name: r'headerBlurIntensity',
      type: IsarType.double,
    ),
    r'homeDarkness': PropertySchema(
      id: 74,
      name: r'homeDarkness',
      type: IsarType.double,
    ),
    r'homeRedesignV1': PropertySchema(
      id: 75,
      name: r'homeRedesignV1',
      type: IsarType.bool,
    ),
    r'homeSectionOrder': PropertySchema(
      id: 76,
      name: r'homeSectionOrder',
      type: IsarType.stringList,
    ),
    r'inactiveLyricsOpacity': PropertySchema(
      id: 77,
      name: r'inactiveLyricsOpacity',
      type: IsarType.double,
    ),
    r'includeSystemAndMessagingAudio': PropertySchema(
      id: 78,
      name: r'includeSystemAndMessagingAudio',
      type: IsarType.bool,
    ),
    r'infiniteTabSwipe': PropertySchema(
      id: 79,
      name: r'infiniteTabSwipe',
      type: IsarType.bool,
    ),
    r'keepBackgroundGradient': PropertySchema(
      id: 80,
      name: r'keepBackgroundGradient',
      type: IsarType.bool,
    ),
    r'keepScreenAwake': PropertySchema(
      id: 81,
      name: r'keepScreenAwake',
      type: IsarType.bool,
    ),
    r'keepSongProgress': PropertySchema(
      id: 82,
      name: r'keepSongProgress',
      type: IsarType.bool,
    ),
    r'language': PropertySchema(
      id: 83,
      name: r'language',
      type: IsarType.string,
    ),
    r'lastPlayedSongId': PropertySchema(
      id: 84,
      name: r'lastPlayedSongId',
      type: IsarType.long,
    ),
    r'lastPositionMs': PropertySchema(
      id: 85,
      name: r'lastPositionMs',
      type: IsarType.long,
    ),
    r'lastQueueIndex': PropertySchema(
      id: 86,
      name: r'lastQueueIndex',
      type: IsarType.long,
    ),
    r'lastQueueSongIds': PropertySchema(
      id: 87,
      name: r'lastQueueSongIds',
      type: IsarType.longList,
    ),
    r'letterSpacingPercent': PropertySchema(
      id: 88,
      name: r'letterSpacingPercent',
      type: IsarType.double,
    ),
    r'libraryDarkness': PropertySchema(
      id: 89,
      name: r'libraryDarkness',
      type: IsarType.double,
    ),
    r'libraryFolders': PropertySchema(
      id: 90,
      name: r'libraryFolders',
      type: IsarType.stringList,
    ),
    r'libraryPins': PropertySchema(
      id: 91,
      name: r'libraryPins',
      type: IsarType.stringList,
    ),
    r'likeCelebrationAnimation': PropertySchema(
      id: 92,
      name: r'likeCelebrationAnimation',
      type: IsarType.bool,
    ),
    r'lyricsAlignment': PropertySchema(
      id: 93,
      name: r'lyricsAlignment',
      type: IsarType.string,
    ),
    r'lyricsBlurIntensity': PropertySchema(
      id: 94,
      name: r'lyricsBlurIntensity',
      type: IsarType.double,
    ),
    r'lyricsDarkness': PropertySchema(
      id: 95,
      name: r'lyricsDarkness',
      type: IsarType.double,
    ),
    r'lyricsFontScale': PropertySchema(
      id: 96,
      name: r'lyricsFontScale',
      type: IsarType.double,
    ),
    r'lyricsGestureTutorialSeen': PropertySchema(
      id: 97,
      name: r'lyricsGestureTutorialSeen',
      type: IsarType.bool,
    ),
    r'lyricsItalic': PropertySchema(
      id: 98,
      name: r'lyricsItalic',
      type: IsarType.bool,
    ),
    r'lyricsLineSpacing': PropertySchema(
      id: 99,
      name: r'lyricsLineSpacing',
      type: IsarType.double,
    ),
    r'lyricsNoLineGrouping': PropertySchema(
      id: 100,
      name: r'lyricsNoLineGrouping',
      type: IsarType.bool,
    ),
    r'lyricsOffsetEarlierMigrated': PropertySchema(
      id: 101,
      name: r'lyricsOffsetEarlierMigrated',
      type: IsarType.bool,
    ),
    r'lyricsOffsetMs': PropertySchema(
      id: 102,
      name: r'lyricsOffsetMs',
      type: IsarType.long,
    ),
    r'lyricsOffsetPerSongMigrated': PropertySchema(
      id: 103,
      name: r'lyricsOffsetPerSongMigrated',
      type: IsarType.bool,
    ),
    r'lyricsOwnBackground': PropertySchema(
      id: 104,
      name: r'lyricsOwnBackground',
      type: IsarType.bool,
    ),
    r'lyricsProvider': PropertySchema(
      id: 105,
      name: r'lyricsProvider',
      type: IsarType.string,
    ),
    r'lyricsProviderOrder': PropertySchema(
      id: 106,
      name: r'lyricsProviderOrder',
      type: IsarType.stringList,
    ),
    r'lyricsProviderWordSyncMigrated': PropertySchema(
      id: 107,
      name: r'lyricsProviderWordSyncMigrated',
      type: IsarType.bool,
    ),
    r'lyricsProvidersOff': PropertySchema(
      id: 108,
      name: r'lyricsProvidersOff',
      type: IsarType.stringList,
    ),
    r'lyricsStyle': PropertySchema(
      id: 109,
      name: r'lyricsStyle',
      type: IsarType.string,
    ),
    r'lyricsSyncStyle': PropertySchema(
      id: 110,
      name: r'lyricsSyncStyle',
      type: IsarType.string,
    ),
    r'lyricsTextCase': PropertySchema(
      id: 111,
      name: r'lyricsTextCase',
      type: IsarType.string,
    ),
    r'lyricsWeightOverride': PropertySchema(
      id: 112,
      name: r'lyricsWeightOverride',
      type: IsarType.long,
    ),
    r'm3StyledIcons': PropertySchema(
      id: 113,
      name: r'm3StyledIcons',
      type: IsarType.bool,
    ),
    r'musicBarBlurIntensity': PropertySchema(
      id: 114,
      name: r'musicBarBlurIntensity',
      type: IsarType.double,
    ),
    r'musicBarStylePref': PropertySchema(
      id: 115,
      name: r'musicBarStylePref',
      type: IsarType.string,
    ),
    r'musicDarkness': PropertySchema(
      id: 116,
      name: r'musicDarkness',
      type: IsarType.double,
    ),
    r'navTabOrder': PropertySchema(
      id: 117,
      name: r'navTabOrder',
      type: IsarType.stringList,
    ),
    r'navbarBlurIntensity': PropertySchema(
      id: 118,
      name: r'navbarBlurIntensity',
      type: IsarType.double,
    ),
    r'navbarStylePref': PropertySchema(
      id: 119,
      name: r'navbarStylePref',
      type: IsarType.string,
    ),
    r'newNavbar': PropertySchema(
      id: 120,
      name: r'newNavbar',
      type: IsarType.bool,
    ),
    r'pageHeaderBlurPref': PropertySchema(
      id: 121,
      name: r'pageHeaderBlurPref',
      type: IsarType.bool,
    ),
    r'pauseOnDuck': PropertySchema(
      id: 122,
      name: r'pauseOnDuck',
      type: IsarType.bool,
    ),
    r'permanentAudioFocusChange': PropertySchema(
      id: 123,
      name: r'permanentAudioFocusChange',
      type: IsarType.bool,
    ),
    r'persistQueue': PropertySchema(
      id: 124,
      name: r'persistQueue',
      type: IsarType.bool,
    ),
    r'pillMusicBarPref': PropertySchema(
      id: 125,
      name: r'pillMusicBarPref',
      type: IsarType.bool,
    ),
    r'playPauseStopFadeLength': PropertySchema(
      id: 126,
      name: r'playPauseStopFadeLength',
      type: IsarType.long,
    ),
    r'playerBlurIntensity': PropertySchema(
      id: 127,
      name: r'playerBlurIntensity',
      type: IsarType.double,
    ),
    r'playerBlurStylePref': PropertySchema(
      id: 128,
      name: r'playerBlurStylePref',
      type: IsarType.string,
    ),
    r'playerDynamicBackground': PropertySchema(
      id: 129,
      name: r'playerDynamicBackground',
      type: IsarType.bool,
    ),
    r'playerLyricLine': PropertySchema(
      id: 130,
      name: r'playerLyricLine',
      type: IsarType.bool,
    ),
    r'playerLyricLineTransition': PropertySchema(
      id: 131,
      name: r'playerLyricLineTransition',
      type: IsarType.string,
    ),
    r'playerStyle': PropertySchema(
      id: 132,
      name: r'playerStyle',
      type: IsarType.string,
    ),
    r'playerStyleAccent': PropertySchema(
      id: 133,
      name: r'playerStyleAccent',
      type: IsarType.bool,
    ),
    r'playerStyleBlur': PropertySchema(
      id: 134,
      name: r'playerStyleBlur',
      type: IsarType.bool,
    ),
    r'progressBarDesign': PropertySchema(
      id: 135,
      name: r'progressBarDesign',
      type: IsarType.long,
    ),
    r'progressBarThickness': PropertySchema(
      id: 136,
      name: r'progressBarThickness',
      type: IsarType.double,
    ),
    r'progressFreezeWhenPaused': PropertySchema(
      id: 137,
      name: r'progressFreezeWhenPaused',
      type: IsarType.bool,
    ),
    r'progressGrowThumbOnDrag': PropertySchema(
      id: 138,
      name: r'progressGrowThumbOnDrag',
      type: IsarType.bool,
    ),
    r'progressInactiveOpacity': PropertySchema(
      id: 139,
      name: r'progressInactiveOpacity',
      type: IsarType.double,
    ),
    r'progressThumbGap': PropertySchema(
      id: 140,
      name: r'progressThumbGap',
      type: IsarType.double,
    ),
    r'progressThumbHeight': PropertySchema(
      id: 141,
      name: r'progressThumbHeight',
      type: IsarType.double,
    ),
    r'progressThumbStyle': PropertySchema(
      id: 142,
      name: r'progressThumbStyle',
      type: IsarType.long,
    ),
    r'progressThumbWidth': PropertySchema(
      id: 143,
      name: r'progressThumbWidth',
      type: IsarType.double,
    ),
    r'progressWaveFromStart': PropertySchema(
      id: 144,
      name: r'progressWaveFromStart',
      type: IsarType.bool,
    ),
    r'progressWaveHeight': PropertySchema(
      id: 145,
      name: r'progressWaveHeight',
      type: IsarType.double,
    ),
    r'progressWaveLength': PropertySchema(
      id: 146,
      name: r'progressWaveLength',
      type: IsarType.double,
    ),
    r'progressWaveSpeed': PropertySchema(
      id: 147,
      name: r'progressWaveSpeed',
      type: IsarType.double,
    ),
    r'qualityBadgeColors': PropertySchema(
      id: 148,
      name: r'qualityBadgeColors',
      type: IsarType.long,
    ),
    r'qualityBadgeFields': PropertySchema(
      id: 149,
      name: r'qualityBadgeFields',
      type: IsarType.long,
    ),
    r'qualityBadgeIcon': PropertySchema(
      id: 150,
      name: r'qualityBadgeIcon',
      type: IsarType.long,
    ),
    r'qualityBadgeLayout': PropertySchema(
      id: 151,
      name: r'qualityBadgeLayout',
      type: IsarType.long,
    ),
    r'qualityBadgeLook': PropertySchema(
      id: 152,
      name: r'qualityBadgeLook',
      type: IsarType.long,
    ),
    r'qualityBadgeSeparator': PropertySchema(
      id: 153,
      name: r'qualityBadgeSeparator',
      type: IsarType.long,
    ),
    r'qualityBadgeShape': PropertySchema(
      id: 154,
      name: r'qualityBadgeShape',
      type: IsarType.long,
    ),
    r'repeatMode': PropertySchema(
      id: 155,
      name: r'repeatMode',
      type: IsarType.long,
    ),
    r'resumeAfterCall': PropertySchema(
      id: 156,
      name: r'resumeAfterCall',
      type: IsarType.bool,
    ),
    r'resumeOnBluetoothConnect': PropertySchema(
      id: 157,
      name: r'resumeOnBluetoothConnect',
      type: IsarType.bool,
    ),
    r'resumeOnStart': PropertySchema(
      id: 158,
      name: r'resumeOnStart',
      type: IsarType.bool,
    ),
    r'saveDynamicColor': PropertySchema(
      id: 159,
      name: r'saveDynamicColor',
      type: IsarType.bool,
    ),
    r'searchPlaysOnlySong': PropertySchema(
      id: 160,
      name: r'searchPlaysOnlySong',
      type: IsarType.bool,
    ),
    r'segmentedUtilityButtons': PropertySchema(
      id: 161,
      name: r'segmentedUtilityButtons',
      type: IsarType.bool,
    ),
    r'selectedAvatarAsset': PropertySchema(
      id: 162,
      name: r'selectedAvatarAsset',
      type: IsarType.string,
    ),
    r'settingsV2': PropertySchema(
      id: 163,
      name: r'settingsV2',
      type: IsarType.bool,
    ),
    r'settingsV3': PropertySchema(
      id: 164,
      name: r'settingsV3',
      type: IsarType.bool,
    ),
    r'sheetBlurIntensity': PropertySchema(
      id: 165,
      name: r'sheetBlurIntensity',
      type: IsarType.double,
    ),
    r'showAlbumInQuickPicks': PropertySchema(
      id: 166,
      name: r'showAlbumInQuickPicks',
      type: IsarType.bool,
    ),
    r'showAlbumNextToArtist': PropertySchema(
      id: 167,
      name: r'showAlbumNextToArtist',
      type: IsarType.bool,
    ),
    r'showHeaderProfilePhoto': PropertySchema(
      id: 168,
      name: r'showHeaderProfilePhoto',
      type: IsarType.bool,
    ),
    r'showHomeAlbums': PropertySchema(
      id: 169,
      name: r'showHomeAlbums',
      type: IsarType.bool,
    ),
    r'showHomeArtists': PropertySchema(
      id: 170,
      name: r'showHomeArtists',
      type: IsarType.bool,
    ),
    r'showHomeGenres': PropertySchema(
      id: 171,
      name: r'showHomeGenres',
      type: IsarType.bool,
    ),
    r'showHomePlaylists': PropertySchema(
      id: 172,
      name: r'showHomePlaylists',
      type: IsarType.bool,
    ),
    r'showHomeRecent': PropertySchema(
      id: 173,
      name: r'showHomeRecent',
      type: IsarType.bool,
    ),
    r'showLyricsRomanization': PropertySchema(
      id: 174,
      name: r'showLyricsRomanization',
      type: IsarType.bool,
    ),
    r'showLyricsTranslation': PropertySchema(
      id: 175,
      name: r'showLyricsTranslation',
      type: IsarType.bool,
    ),
    r'showPerformanceOptimizer': PropertySchema(
      id: 176,
      name: r'showPerformanceOptimizer',
      type: IsarType.bool,
    ),
    r'showQualityBadge': PropertySchema(
      id: 177,
      name: r'showQualityBadge',
      type: IsarType.bool,
    ),
    r'showRemainingTime': PropertySchema(
      id: 178,
      name: r'showRemainingTime',
      type: IsarType.bool,
    ),
    r'shuffle': PropertySchema(id: 179, name: r'shuffle', type: IsarType.bool),
    r'songsDarkness': PropertySchema(
      id: 180,
      name: r'songsDarkness',
      type: IsarType.double,
    ),
    r'sortAscending': PropertySchema(
      id: 181,
      name: r'sortAscending',
      type: IsarType.bool,
    ),
    r'sortStrategyIndex': PropertySchema(
      id: 182,
      name: r'sortStrategyIndex',
      type: IsarType.long,
    ),
    r'stackSansDefaultMigrated': PropertySchema(
      id: 183,
      name: r'stackSansDefaultMigrated',
      type: IsarType.bool,
    ),
    r'statusBarBlur': PropertySchema(
      id: 184,
      name: r'statusBarBlur',
      type: IsarType.bool,
    ),
    r'statusBarBlurIntensity': PropertySchema(
      id: 185,
      name: r'statusBarBlurIntensity',
      type: IsarType.double,
    ),
    r'stopOnTaskRemoved': PropertySchema(
      id: 186,
      name: r'stopOnTaskRemoved',
      type: IsarType.bool,
    ),
    r'swipeToSwitchTabs': PropertySchema(
      id: 187,
      name: r'swipeToSwitchTabs',
      type: IsarType.bool,
    ),
    r'useNewFont': PropertySchema(
      id: 188,
      name: r'useNewFont',
      type: IsarType.bool,
    ),
    r'useNewFontLyrics': PropertySchema(
      id: 189,
      name: r'useNewFontLyrics',
      type: IsarType.bool,
    ),
    r'userName': PropertySchema(
      id: 190,
      name: r'userName',
      type: IsarType.string,
    ),
    r'userPhotoPath': PropertySchema(
      id: 191,
      name: r'userPhotoPath',
      type: IsarType.string,
    ),
    r'volume': PropertySchema(id: 192, name: r'volume', type: IsarType.double),
  },

  estimateSize: _appSettingsEstimateSize,
  serialize: _appSettingsSerialize,
  deserialize: _appSettingsDeserialize,
  deserializeProp: _appSettingsDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _appSettingsGetId,
  getLinks: _appSettingsGetLinks,
  attach: _appSettingsAttach,
  version: '3.4.1',
);

int _appSettingsEstimateSize(
  AppSettings object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.appBlurStylePref;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.customBackgroundImagePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.customFontFamily.length * 3;
  {
    final value = object.customFontFamilyLyrics;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.customFontWeightLyrics.length * 3;
  bytesCount += 3 + object.globalEqualizerGains.length * 8;
  bytesCount += 3 + object.homeSectionOrder.length * 3;
  {
    for (var i = 0; i < object.homeSectionOrder.length; i++) {
      final value = object.homeSectionOrder[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.language.length * 3;
  bytesCount += 3 + object.lastQueueSongIds.length * 8;
  bytesCount += 3 + object.libraryFolders.length * 3;
  {
    for (var i = 0; i < object.libraryFolders.length; i++) {
      final value = object.libraryFolders[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.libraryPins.length * 3;
  {
    for (var i = 0; i < object.libraryPins.length; i++) {
      final value = object.libraryPins[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.lyricsAlignment.length * 3;
  bytesCount += 3 + object.lyricsProvider.length * 3;
  bytesCount += 3 + object.lyricsProviderOrder.length * 3;
  {
    for (var i = 0; i < object.lyricsProviderOrder.length; i++) {
      final value = object.lyricsProviderOrder[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.lyricsProvidersOff.length * 3;
  {
    for (var i = 0; i < object.lyricsProvidersOff.length; i++) {
      final value = object.lyricsProvidersOff[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.lyricsStyle.length * 3;
  bytesCount += 3 + object.lyricsSyncStyle.length * 3;
  bytesCount += 3 + object.lyricsTextCase.length * 3;
  {
    final value = object.musicBarStylePref;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.navTabOrder.length * 3;
  {
    for (var i = 0; i < object.navTabOrder.length; i++) {
      final value = object.navTabOrder[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.navbarStylePref;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.playerBlurStylePref;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.playerLyricLineTransition.length * 3;
  bytesCount += 3 + object.playerStyle.length * 3;
  bytesCount += 3 + object.selectedAvatarAsset.length * 3;
  bytesCount += 3 + object.userName.length * 3;
  bytesCount += 3 + object.userPhotoPath.length * 3;
  return bytesCount;
}

void _appSettingsSerialize(
  AppSettings object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.accentColor);
  writer.writeDouble(offsets[1], object.accentVibrancy);
  writer.writeLong(offsets[2], object.activeLyricsFontWeightDelta);
  writer.writeDouble(offsets[3], object.activeLyricsIntensity);
  writer.writeBool(offsets[4], object.activeLyricsIntensityDefaultMigrated);
  writer.writeLong(offsets[5], object.albumSortOptionIndex);
  writer.writeBool(offsets[6], object.alwaysBlurSheets);
  writer.writeBool(offsets[7], object.ambientColorBackground);
  writer.writeBool(offsets[8], object.animateBackgroundGradient);
  writer.writeBool(offsets[9], object.animatePlayerGradient);
  writer.writeString(offsets[10], object.appBlurStylePref);
  writer.writeBool(offsets[11], object.artistGroupByAlbum);
  writer.writeLong(offsets[12], object.artistSortOptionIndex);
  writer.writeLong(offsets[13], object.artworkVisualizer);
  writer.writeLong(offsets[14], object.artworkVisualizerColors);
  writer.writeLong(offsets[15], object.artworkVisualizerIntensity);
  writer.writeLong(offsets[16], object.artworkVisualizerSyncMs);
  writer.writeLong(offsets[17], object.audioBackCacheSizeMB);
  writer.writeLong(offsets[18], object.audioCacheSecs);
  writer.writeLong(offsets[19], object.audioCacheSizeMB);
  writer.writeBool(offsets[20], object.audioFocus);
  writer.writeBool(offsets[21], object.audioFocusReleaseOnPause);
  writer.writeBool(offsets[22], object.audioFocusRequestOnPlay);
  writer.writeBool(offsets[23], object.audioFocusRestartOnGain);
  writer.writeBool(offsets[24], object.audioFocusStopOnOtherSession);
  writer.writeBool(offsets[25], object.autoLyricsFallback);
  writer.writeBool(offsets[26], object.avatarDynamicColor);
  writer.writeDouble(offsets[27], object.bgBrightness);
  writer.writeDouble(offsets[28], object.bgOpacity);
  writer.writeBool(offsets[29], object.blurMusicBarPref);
  writer.writeBool(offsets[30], object.blurNavbar);
  writer.writeBool(offsets[31], object.blurredArtworkForLyrics);
  writer.writeBool(offsets[32], object.cardAccentBackground);
  writer.writeBool(offsets[33], object.cardAccentColors);
  writer.writeBool(offsets[34], object.cardBlackBackground);
  writer.writeLong(offsets[35], object.collectionSortOptionIndex);
  writer.writeString(offsets[36], object.customBackgroundImagePath);
  writer.writeString(offsets[37], object.customFontFamily);
  writer.writeString(offsets[38], object.customFontFamilyLyrics);
  writer.writeLong(offsets[39], object.customFontWeight);
  writer.writeLong(offsets[40], object.customFontWeightDelta);
  writer.writeString(offsets[41], object.customFontWeightLyrics);
  writer.writeLong(offsets[42], object.customFontWeightLyricsDelta);
  writer.writeBool(offsets[43], object.darkTheme);
  writer.writeDouble(offsets[44], object.desktopBackgroundDarkness);
  writer.writeBool(offsets[45], object.desktopSidebarNav);
  writer.writeDouble(offsets[46], object.desktopUiScale);
  writer.writeBool(offsets[47], object.disableAnimatedDuration);
  writer.writeBool(offsets[48], object.disableBlur);
  writer.writeBool(offsets[49], object.disableHaptics);
  writer.writeBool(offsets[50], object.disableSquiggle);
  writer.writeBool(offsets[51], object.downloadArtwork);
  writer.writeBool(offsets[52], object.dynamicAccentColor);
  writer.writeBool(offsets[53], object.dynamicColorActiveLyrics);
  writer.writeBool(offsets[54], object.dynamicLyrics);
  writer.writeBool(offsets[55], object.enableAudioCache);
  writer.writeBool(offsets[56], object.enableDynamicTheming);
  writer.writeBool(offsets[57], object.enableInternet);
  writer.writeBool(offsets[58], object.enableLyricsGradient);
  writer.writeBool(offsets[59], object.enablePlayerGradient);
  writer.writeBool(offsets[60], object.enableSlideGesture);
  writer.writeBool(offsets[61], object.equalizerEnabled);
  writer.writeBool(offsets[62], object.equalizerGlobalMode);
  writer.writeBool(offsets[63], object.exclusiveHardwareMode);
  writer.writeBool(offsets[64], object.fadePlayPauseStop);
  writer.writeBool(offsets[65], object.firstTimeEqualizer);
  writer.writeBool(offsets[66], object.forceHighRefreshRate);
  writer.writeBool(offsets[67], object.frostedMusicBarPref);
  writer.writeBool(offsets[68], object.frostedNavbar);
  writer.writeBool(offsets[69], object.fullAccentColors);
  writer.writeLong(offsets[70], object.genreSortOptionIndex);
  writer.writeDoubleList(offsets[71], object.globalEqualizerGains);
  writer.writeLong(offsets[72], object.hapticStrength);
  writer.writeDouble(offsets[73], object.headerBlurIntensity);
  writer.writeDouble(offsets[74], object.homeDarkness);
  writer.writeBool(offsets[75], object.homeRedesignV1);
  writer.writeStringList(offsets[76], object.homeSectionOrder);
  writer.writeDouble(offsets[77], object.inactiveLyricsOpacity);
  writer.writeBool(offsets[78], object.includeSystemAndMessagingAudio);
  writer.writeBool(offsets[79], object.infiniteTabSwipe);
  writer.writeBool(offsets[80], object.keepBackgroundGradient);
  writer.writeBool(offsets[81], object.keepScreenAwake);
  writer.writeBool(offsets[82], object.keepSongProgress);
  writer.writeString(offsets[83], object.language);
  writer.writeLong(offsets[84], object.lastPlayedSongId);
  writer.writeLong(offsets[85], object.lastPositionMs);
  writer.writeLong(offsets[86], object.lastQueueIndex);
  writer.writeLongList(offsets[87], object.lastQueueSongIds);
  writer.writeDouble(offsets[88], object.letterSpacingPercent);
  writer.writeDouble(offsets[89], object.libraryDarkness);
  writer.writeStringList(offsets[90], object.libraryFolders);
  writer.writeStringList(offsets[91], object.libraryPins);
  writer.writeBool(offsets[92], object.likeCelebrationAnimation);
  writer.writeString(offsets[93], object.lyricsAlignment);
  writer.writeDouble(offsets[94], object.lyricsBlurIntensity);
  writer.writeDouble(offsets[95], object.lyricsDarkness);
  writer.writeDouble(offsets[96], object.lyricsFontScale);
  writer.writeBool(offsets[97], object.lyricsGestureTutorialSeen);
  writer.writeBool(offsets[98], object.lyricsItalic);
  writer.writeDouble(offsets[99], object.lyricsLineSpacing);
  writer.writeBool(offsets[100], object.lyricsNoLineGrouping);
  writer.writeBool(offsets[101], object.lyricsOffsetEarlierMigrated);
  writer.writeLong(offsets[102], object.lyricsOffsetMs);
  writer.writeBool(offsets[103], object.lyricsOffsetPerSongMigrated);
  writer.writeBool(offsets[104], object.lyricsOwnBackground);
  writer.writeString(offsets[105], object.lyricsProvider);
  writer.writeStringList(offsets[106], object.lyricsProviderOrder);
  writer.writeBool(offsets[107], object.lyricsProviderWordSyncMigrated);
  writer.writeStringList(offsets[108], object.lyricsProvidersOff);
  writer.writeString(offsets[109], object.lyricsStyle);
  writer.writeString(offsets[110], object.lyricsSyncStyle);
  writer.writeString(offsets[111], object.lyricsTextCase);
  writer.writeLong(offsets[112], object.lyricsWeightOverride);
  writer.writeBool(offsets[113], object.m3StyledIcons);
  writer.writeDouble(offsets[114], object.musicBarBlurIntensity);
  writer.writeString(offsets[115], object.musicBarStylePref);
  writer.writeDouble(offsets[116], object.musicDarkness);
  writer.writeStringList(offsets[117], object.navTabOrder);
  writer.writeDouble(offsets[118], object.navbarBlurIntensity);
  writer.writeString(offsets[119], object.navbarStylePref);
  writer.writeBool(offsets[120], object.newNavbar);
  writer.writeBool(offsets[121], object.pageHeaderBlurPref);
  writer.writeBool(offsets[122], object.pauseOnDuck);
  writer.writeBool(offsets[123], object.permanentAudioFocusChange);
  writer.writeBool(offsets[124], object.persistQueue);
  writer.writeBool(offsets[125], object.pillMusicBarPref);
  writer.writeLong(offsets[126], object.playPauseStopFadeLength);
  writer.writeDouble(offsets[127], object.playerBlurIntensity);
  writer.writeString(offsets[128], object.playerBlurStylePref);
  writer.writeBool(offsets[129], object.playerDynamicBackground);
  writer.writeBool(offsets[130], object.playerLyricLine);
  writer.writeString(offsets[131], object.playerLyricLineTransition);
  writer.writeString(offsets[132], object.playerStyle);
  writer.writeBool(offsets[133], object.playerStyleAccent);
  writer.writeBool(offsets[134], object.playerStyleBlur);
  writer.writeLong(offsets[135], object.progressBarDesign);
  writer.writeDouble(offsets[136], object.progressBarThickness);
  writer.writeBool(offsets[137], object.progressFreezeWhenPaused);
  writer.writeBool(offsets[138], object.progressGrowThumbOnDrag);
  writer.writeDouble(offsets[139], object.progressInactiveOpacity);
  writer.writeDouble(offsets[140], object.progressThumbGap);
  writer.writeDouble(offsets[141], object.progressThumbHeight);
  writer.writeLong(offsets[142], object.progressThumbStyle);
  writer.writeDouble(offsets[143], object.progressThumbWidth);
  writer.writeBool(offsets[144], object.progressWaveFromStart);
  writer.writeDouble(offsets[145], object.progressWaveHeight);
  writer.writeDouble(offsets[146], object.progressWaveLength);
  writer.writeDouble(offsets[147], object.progressWaveSpeed);
  writer.writeLong(offsets[148], object.qualityBadgeColors);
  writer.writeLong(offsets[149], object.qualityBadgeFields);
  writer.writeLong(offsets[150], object.qualityBadgeIcon);
  writer.writeLong(offsets[151], object.qualityBadgeLayout);
  writer.writeLong(offsets[152], object.qualityBadgeLook);
  writer.writeLong(offsets[153], object.qualityBadgeSeparator);
  writer.writeLong(offsets[154], object.qualityBadgeShape);
  writer.writeLong(offsets[155], object.repeatMode);
  writer.writeBool(offsets[156], object.resumeAfterCall);
  writer.writeBool(offsets[157], object.resumeOnBluetoothConnect);
  writer.writeBool(offsets[158], object.resumeOnStart);
  writer.writeBool(offsets[159], object.saveDynamicColor);
  writer.writeBool(offsets[160], object.searchPlaysOnlySong);
  writer.writeBool(offsets[161], object.segmentedUtilityButtons);
  writer.writeString(offsets[162], object.selectedAvatarAsset);
  writer.writeBool(offsets[163], object.settingsV2);
  writer.writeBool(offsets[164], object.settingsV3);
  writer.writeDouble(offsets[165], object.sheetBlurIntensity);
  writer.writeBool(offsets[166], object.showAlbumInQuickPicks);
  writer.writeBool(offsets[167], object.showAlbumNextToArtist);
  writer.writeBool(offsets[168], object.showHeaderProfilePhoto);
  writer.writeBool(offsets[169], object.showHomeAlbums);
  writer.writeBool(offsets[170], object.showHomeArtists);
  writer.writeBool(offsets[171], object.showHomeGenres);
  writer.writeBool(offsets[172], object.showHomePlaylists);
  writer.writeBool(offsets[173], object.showHomeRecent);
  writer.writeBool(offsets[174], object.showLyricsRomanization);
  writer.writeBool(offsets[175], object.showLyricsTranslation);
  writer.writeBool(offsets[176], object.showPerformanceOptimizer);
  writer.writeBool(offsets[177], object.showQualityBadge);
  writer.writeBool(offsets[178], object.showRemainingTime);
  writer.writeBool(offsets[179], object.shuffle);
  writer.writeDouble(offsets[180], object.songsDarkness);
  writer.writeBool(offsets[181], object.sortAscending);
  writer.writeLong(offsets[182], object.sortStrategyIndex);
  writer.writeBool(offsets[183], object.stackSansDefaultMigrated);
  writer.writeBool(offsets[184], object.statusBarBlur);
  writer.writeDouble(offsets[185], object.statusBarBlurIntensity);
  writer.writeBool(offsets[186], object.stopOnTaskRemoved);
  writer.writeBool(offsets[187], object.swipeToSwitchTabs);
  writer.writeBool(offsets[188], object.useNewFont);
  writer.writeBool(offsets[189], object.useNewFontLyrics);
  writer.writeString(offsets[190], object.userName);
  writer.writeString(offsets[191], object.userPhotoPath);
  writer.writeDouble(offsets[192], object.volume);
}

AppSettings _appSettingsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AppSettings();
  object.accentColor = reader.readLong(offsets[0]);
  object.accentVibrancy = reader.readDoubleOrNull(offsets[1]);
  object.activeLyricsFontWeightDelta = reader.readLong(offsets[2]);
  object.activeLyricsIntensity = reader.readDouble(offsets[3]);
  object.activeLyricsIntensityDefaultMigrated = reader.readBool(offsets[4]);
  object.albumSortOptionIndex = reader.readLong(offsets[5]);
  object.alwaysBlurSheets = reader.readBool(offsets[6]);
  object.ambientColorBackground = reader.readBool(offsets[7]);
  object.animateBackgroundGradient = reader.readBool(offsets[8]);
  object.animatePlayerGradient = reader.readBool(offsets[9]);
  object.appBlurStylePref = reader.readStringOrNull(offsets[10]);
  object.artistGroupByAlbum = reader.readBool(offsets[11]);
  object.artistSortOptionIndex = reader.readLong(offsets[12]);
  object.artworkVisualizer = reader.readLongOrNull(offsets[13]);
  object.artworkVisualizerColors = reader.readLongOrNull(offsets[14]);
  object.artworkVisualizerIntensity = reader.readLongOrNull(offsets[15]);
  object.artworkVisualizerSyncMs = reader.readLongOrNull(offsets[16]);
  object.audioBackCacheSizeMB = reader.readLong(offsets[17]);
  object.audioCacheSecs = reader.readLong(offsets[18]);
  object.audioCacheSizeMB = reader.readLong(offsets[19]);
  object.audioFocus = reader.readBool(offsets[20]);
  object.audioFocusReleaseOnPause = reader.readBool(offsets[21]);
  object.audioFocusRequestOnPlay = reader.readBool(offsets[22]);
  object.audioFocusRestartOnGain = reader.readBool(offsets[23]);
  object.audioFocusStopOnOtherSession = reader.readBool(offsets[24]);
  object.autoLyricsFallback = reader.readBool(offsets[25]);
  object.avatarDynamicColor = reader.readBool(offsets[26]);
  object.bgBrightness = reader.readDouble(offsets[27]);
  object.bgOpacity = reader.readDouble(offsets[28]);
  object.blurMusicBarPref = reader.readBoolOrNull(offsets[29]);
  object.blurNavbar = reader.readBoolOrNull(offsets[30]);
  object.blurredArtworkForLyrics = reader.readBool(offsets[31]);
  object.cardAccentBackground = reader.readBool(offsets[32]);
  object.cardAccentColors = reader.readBool(offsets[33]);
  object.cardBlackBackground = reader.readBool(offsets[34]);
  object.collectionSortOptionIndex = reader.readLong(offsets[35]);
  object.customBackgroundImagePath = reader.readStringOrNull(offsets[36]);
  object.customFontFamily = reader.readString(offsets[37]);
  object.customFontFamilyLyrics = reader.readStringOrNull(offsets[38]);
  object.customFontWeight = reader.readLong(offsets[39]);
  object.customFontWeightDelta = reader.readLong(offsets[40]);
  object.customFontWeightLyrics = reader.readString(offsets[41]);
  object.customFontWeightLyricsDelta = reader.readLong(offsets[42]);
  object.darkTheme = reader.readBool(offsets[43]);
  object.desktopBackgroundDarkness = reader.readDouble(offsets[44]);
  object.desktopSidebarNav = reader.readBoolOrNull(offsets[45]);
  object.desktopUiScale = reader.readDouble(offsets[46]);
  object.disableAnimatedDuration = reader.readBool(offsets[47]);
  object.disableBlur = reader.readBool(offsets[48]);
  object.disableHaptics = reader.readBool(offsets[49]);
  object.disableSquiggle = reader.readBool(offsets[50]);
  object.downloadArtwork = reader.readBool(offsets[51]);
  object.dynamicAccentColor = reader.readBool(offsets[52]);
  object.dynamicColorActiveLyrics = reader.readBool(offsets[53]);
  object.dynamicLyrics = reader.readBool(offsets[54]);
  object.enableAudioCache = reader.readBool(offsets[55]);
  object.enableDynamicTheming = reader.readBool(offsets[56]);
  object.enableInternet = reader.readBool(offsets[57]);
  object.enableLyricsGradient = reader.readBool(offsets[58]);
  object.enablePlayerGradient = reader.readBool(offsets[59]);
  object.enableSlideGesture = reader.readBool(offsets[60]);
  object.equalizerEnabled = reader.readBool(offsets[61]);
  object.equalizerGlobalMode = reader.readBool(offsets[62]);
  object.exclusiveHardwareMode = reader.readBool(offsets[63]);
  object.fadePlayPauseStop = reader.readBool(offsets[64]);
  object.firstTimeEqualizer = reader.readBool(offsets[65]);
  object.forceHighRefreshRate = reader.readBoolOrNull(offsets[66]);
  object.frostedMusicBarPref = reader.readBoolOrNull(offsets[67]);
  object.frostedNavbar = reader.readBool(offsets[68]);
  object.fullAccentColors = reader.readBoolOrNull(offsets[69]);
  object.genreSortOptionIndex = reader.readLong(offsets[70]);
  object.globalEqualizerGains = reader.readDoubleList(offsets[71]) ?? [];
  object.hapticStrength = reader.readLong(offsets[72]);
  object.headerBlurIntensity = reader.readDouble(offsets[73]);
  object.homeDarkness = reader.readDouble(offsets[74]);
  object.homeRedesignV1 = reader.readBool(offsets[75]);
  object.homeSectionOrder = reader.readStringList(offsets[76]) ?? [];
  object.id = id;
  object.inactiveLyricsOpacity = reader.readDoubleOrNull(offsets[77]);
  object.includeSystemAndMessagingAudio = reader.readBool(offsets[78]);
  object.infiniteTabSwipe = reader.readBool(offsets[79]);
  object.keepBackgroundGradient = reader.readBool(offsets[80]);
  object.keepScreenAwake = reader.readBoolOrNull(offsets[81]);
  object.keepSongProgress = reader.readBool(offsets[82]);
  object.language = reader.readString(offsets[83]);
  object.lastPlayedSongId = reader.readLongOrNull(offsets[84]);
  object.lastPositionMs = reader.readLong(offsets[85]);
  object.lastQueueIndex = reader.readLong(offsets[86]);
  object.lastQueueSongIds = reader.readLongList(offsets[87]) ?? [];
  object.letterSpacingPercent = reader.readDouble(offsets[88]);
  object.libraryDarkness = reader.readDouble(offsets[89]);
  object.libraryFolders = reader.readStringList(offsets[90]) ?? [];
  object.libraryPins = reader.readStringList(offsets[91]) ?? [];
  object.likeCelebrationAnimation = reader.readBoolOrNull(offsets[92]);
  object.lyricsAlignment = reader.readString(offsets[93]);
  object.lyricsBlurIntensity = reader.readDouble(offsets[94]);
  object.lyricsDarkness = reader.readDouble(offsets[95]);
  object.lyricsFontScale = reader.readDouble(offsets[96]);
  object.lyricsGestureTutorialSeen = reader.readBool(offsets[97]);
  object.lyricsItalic = reader.readBool(offsets[98]);
  object.lyricsLineSpacing = reader.readDouble(offsets[99]);
  object.lyricsNoLineGrouping = reader.readBool(offsets[100]);
  object.lyricsOffsetEarlierMigrated = reader.readBool(offsets[101]);
  object.lyricsOffsetMs = reader.readLong(offsets[102]);
  object.lyricsOffsetPerSongMigrated = reader.readBool(offsets[103]);
  object.lyricsOwnBackground = reader.readBool(offsets[104]);
  object.lyricsProvider = reader.readString(offsets[105]);
  object.lyricsProviderOrder = reader.readStringList(offsets[106]) ?? [];
  object.lyricsProviderWordSyncMigrated = reader.readBool(offsets[107]);
  object.lyricsProvidersOff = reader.readStringList(offsets[108]) ?? [];
  object.lyricsStyle = reader.readString(offsets[109]);
  object.lyricsSyncStyle = reader.readString(offsets[110]);
  object.lyricsTextCase = reader.readString(offsets[111]);
  object.lyricsWeightOverride = reader.readLong(offsets[112]);
  object.m3StyledIcons = reader.readBool(offsets[113]);
  object.musicBarBlurIntensity = reader.readDouble(offsets[114]);
  object.musicBarStylePref = reader.readStringOrNull(offsets[115]);
  object.musicDarkness = reader.readDouble(offsets[116]);
  object.navTabOrder = reader.readStringList(offsets[117]) ?? [];
  object.navbarBlurIntensity = reader.readDouble(offsets[118]);
  object.navbarStylePref = reader.readStringOrNull(offsets[119]);
  object.newNavbar = reader.readBool(offsets[120]);
  object.pageHeaderBlurPref = reader.readBoolOrNull(offsets[121]);
  object.pauseOnDuck = reader.readBool(offsets[122]);
  object.permanentAudioFocusChange = reader.readBool(offsets[123]);
  object.persistQueue = reader.readBool(offsets[124]);
  object.pillMusicBarPref = reader.readBoolOrNull(offsets[125]);
  object.playPauseStopFadeLength = reader.readLong(offsets[126]);
  object.playerBlurIntensity = reader.readDouble(offsets[127]);
  object.playerBlurStylePref = reader.readStringOrNull(offsets[128]);
  object.playerDynamicBackground = reader.readBool(offsets[129]);
  object.playerLyricLine = reader.readBool(offsets[130]);
  object.playerLyricLineTransition = reader.readString(offsets[131]);
  object.playerStyle = reader.readString(offsets[132]);
  object.playerStyleAccent = reader.readBool(offsets[133]);
  object.playerStyleBlur = reader.readBool(offsets[134]);
  object.progressBarDesign = reader.readLongOrNull(offsets[135]);
  object.progressBarThickness = reader.readDoubleOrNull(offsets[136]);
  object.progressFreezeWhenPaused = reader.readBool(offsets[137]);
  object.progressGrowThumbOnDrag = reader.readBool(offsets[138]);
  object.progressInactiveOpacity = reader.readDoubleOrNull(offsets[139]);
  object.progressThumbGap = reader.readDoubleOrNull(offsets[140]);
  object.progressThumbHeight = reader.readDoubleOrNull(offsets[141]);
  object.progressThumbStyle = reader.readLongOrNull(offsets[142]);
  object.progressThumbWidth = reader.readDoubleOrNull(offsets[143]);
  object.progressWaveFromStart = reader.readBool(offsets[144]);
  object.progressWaveHeight = reader.readDoubleOrNull(offsets[145]);
  object.progressWaveLength = reader.readDoubleOrNull(offsets[146]);
  object.progressWaveSpeed = reader.readDoubleOrNull(offsets[147]);
  object.qualityBadgeColors = reader.readLongOrNull(offsets[148]);
  object.qualityBadgeFields = reader.readLongOrNull(offsets[149]);
  object.qualityBadgeIcon = reader.readLongOrNull(offsets[150]);
  object.qualityBadgeLayout = reader.readLongOrNull(offsets[151]);
  object.qualityBadgeLook = reader.readLongOrNull(offsets[152]);
  object.qualityBadgeSeparator = reader.readLongOrNull(offsets[153]);
  object.qualityBadgeShape = reader.readLongOrNull(offsets[154]);
  object.repeatMode = reader.readLong(offsets[155]);
  object.resumeAfterCall = reader.readBool(offsets[156]);
  object.resumeOnBluetoothConnect = reader.readBool(offsets[157]);
  object.resumeOnStart = reader.readBool(offsets[158]);
  object.saveDynamicColor = reader.readBool(offsets[159]);
  object.searchPlaysOnlySong = reader.readBool(offsets[160]);
  object.segmentedUtilityButtons = reader.readBool(offsets[161]);
  object.selectedAvatarAsset = reader.readString(offsets[162]);
  object.settingsV2 = reader.readBool(offsets[163]);
  object.settingsV3 = reader.readBool(offsets[164]);
  object.sheetBlurIntensity = reader.readDouble(offsets[165]);
  object.showAlbumInQuickPicks = reader.readBool(offsets[166]);
  object.showAlbumNextToArtist = reader.readBool(offsets[167]);
  object.showHeaderProfilePhoto = reader.readBool(offsets[168]);
  object.showHomeAlbums = reader.readBool(offsets[169]);
  object.showHomeArtists = reader.readBool(offsets[170]);
  object.showHomeGenres = reader.readBool(offsets[171]);
  object.showHomePlaylists = reader.readBoolOrNull(offsets[172]);
  object.showHomeRecent = reader.readBool(offsets[173]);
  object.showLyricsRomanization = reader.readBool(offsets[174]);
  object.showLyricsTranslation = reader.readBool(offsets[175]);
  object.showPerformanceOptimizer = reader.readBool(offsets[176]);
  object.showQualityBadge = reader.readBool(offsets[177]);
  object.showRemainingTime = reader.readBoolOrNull(offsets[178]);
  object.shuffle = reader.readBool(offsets[179]);
  object.songsDarkness = reader.readDouble(offsets[180]);
  object.sortAscending = reader.readBool(offsets[181]);
  object.sortStrategyIndex = reader.readLong(offsets[182]);
  object.stackSansDefaultMigrated = reader.readBool(offsets[183]);
  object.statusBarBlur = reader.readBool(offsets[184]);
  object.statusBarBlurIntensity = reader.readDouble(offsets[185]);
  object.stopOnTaskRemoved = reader.readBool(offsets[186]);
  object.swipeToSwitchTabs = reader.readBool(offsets[187]);
  object.useNewFont = reader.readBool(offsets[188]);
  object.useNewFontLyrics = reader.readBool(offsets[189]);
  object.userName = reader.readString(offsets[190]);
  object.userPhotoPath = reader.readString(offsets[191]);
  object.volume = reader.readDouble(offsets[192]);
  return object;
}

P _appSettingsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDoubleOrNull(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readBool(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readLongOrNull(offset)) as P;
    case 14:
      return (reader.readLongOrNull(offset)) as P;
    case 15:
      return (reader.readLongOrNull(offset)) as P;
    case 16:
      return (reader.readLongOrNull(offset)) as P;
    case 17:
      return (reader.readLong(offset)) as P;
    case 18:
      return (reader.readLong(offset)) as P;
    case 19:
      return (reader.readLong(offset)) as P;
    case 20:
      return (reader.readBool(offset)) as P;
    case 21:
      return (reader.readBool(offset)) as P;
    case 22:
      return (reader.readBool(offset)) as P;
    case 23:
      return (reader.readBool(offset)) as P;
    case 24:
      return (reader.readBool(offset)) as P;
    case 25:
      return (reader.readBool(offset)) as P;
    case 26:
      return (reader.readBool(offset)) as P;
    case 27:
      return (reader.readDouble(offset)) as P;
    case 28:
      return (reader.readDouble(offset)) as P;
    case 29:
      return (reader.readBoolOrNull(offset)) as P;
    case 30:
      return (reader.readBoolOrNull(offset)) as P;
    case 31:
      return (reader.readBool(offset)) as P;
    case 32:
      return (reader.readBool(offset)) as P;
    case 33:
      return (reader.readBool(offset)) as P;
    case 34:
      return (reader.readBool(offset)) as P;
    case 35:
      return (reader.readLong(offset)) as P;
    case 36:
      return (reader.readStringOrNull(offset)) as P;
    case 37:
      return (reader.readString(offset)) as P;
    case 38:
      return (reader.readStringOrNull(offset)) as P;
    case 39:
      return (reader.readLong(offset)) as P;
    case 40:
      return (reader.readLong(offset)) as P;
    case 41:
      return (reader.readString(offset)) as P;
    case 42:
      return (reader.readLong(offset)) as P;
    case 43:
      return (reader.readBool(offset)) as P;
    case 44:
      return (reader.readDouble(offset)) as P;
    case 45:
      return (reader.readBoolOrNull(offset)) as P;
    case 46:
      return (reader.readDouble(offset)) as P;
    case 47:
      return (reader.readBool(offset)) as P;
    case 48:
      return (reader.readBool(offset)) as P;
    case 49:
      return (reader.readBool(offset)) as P;
    case 50:
      return (reader.readBool(offset)) as P;
    case 51:
      return (reader.readBool(offset)) as P;
    case 52:
      return (reader.readBool(offset)) as P;
    case 53:
      return (reader.readBool(offset)) as P;
    case 54:
      return (reader.readBool(offset)) as P;
    case 55:
      return (reader.readBool(offset)) as P;
    case 56:
      return (reader.readBool(offset)) as P;
    case 57:
      return (reader.readBool(offset)) as P;
    case 58:
      return (reader.readBool(offset)) as P;
    case 59:
      return (reader.readBool(offset)) as P;
    case 60:
      return (reader.readBool(offset)) as P;
    case 61:
      return (reader.readBool(offset)) as P;
    case 62:
      return (reader.readBool(offset)) as P;
    case 63:
      return (reader.readBool(offset)) as P;
    case 64:
      return (reader.readBool(offset)) as P;
    case 65:
      return (reader.readBool(offset)) as P;
    case 66:
      return (reader.readBoolOrNull(offset)) as P;
    case 67:
      return (reader.readBoolOrNull(offset)) as P;
    case 68:
      return (reader.readBool(offset)) as P;
    case 69:
      return (reader.readBoolOrNull(offset)) as P;
    case 70:
      return (reader.readLong(offset)) as P;
    case 71:
      return (reader.readDoubleList(offset) ?? []) as P;
    case 72:
      return (reader.readLong(offset)) as P;
    case 73:
      return (reader.readDouble(offset)) as P;
    case 74:
      return (reader.readDouble(offset)) as P;
    case 75:
      return (reader.readBool(offset)) as P;
    case 76:
      return (reader.readStringList(offset) ?? []) as P;
    case 77:
      return (reader.readDoubleOrNull(offset)) as P;
    case 78:
      return (reader.readBool(offset)) as P;
    case 79:
      return (reader.readBool(offset)) as P;
    case 80:
      return (reader.readBool(offset)) as P;
    case 81:
      return (reader.readBoolOrNull(offset)) as P;
    case 82:
      return (reader.readBool(offset)) as P;
    case 83:
      return (reader.readString(offset)) as P;
    case 84:
      return (reader.readLongOrNull(offset)) as P;
    case 85:
      return (reader.readLong(offset)) as P;
    case 86:
      return (reader.readLong(offset)) as P;
    case 87:
      return (reader.readLongList(offset) ?? []) as P;
    case 88:
      return (reader.readDouble(offset)) as P;
    case 89:
      return (reader.readDouble(offset)) as P;
    case 90:
      return (reader.readStringList(offset) ?? []) as P;
    case 91:
      return (reader.readStringList(offset) ?? []) as P;
    case 92:
      return (reader.readBoolOrNull(offset)) as P;
    case 93:
      return (reader.readString(offset)) as P;
    case 94:
      return (reader.readDouble(offset)) as P;
    case 95:
      return (reader.readDouble(offset)) as P;
    case 96:
      return (reader.readDouble(offset)) as P;
    case 97:
      return (reader.readBool(offset)) as P;
    case 98:
      return (reader.readBool(offset)) as P;
    case 99:
      return (reader.readDouble(offset)) as P;
    case 100:
      return (reader.readBool(offset)) as P;
    case 101:
      return (reader.readBool(offset)) as P;
    case 102:
      return (reader.readLong(offset)) as P;
    case 103:
      return (reader.readBool(offset)) as P;
    case 104:
      return (reader.readBool(offset)) as P;
    case 105:
      return (reader.readString(offset)) as P;
    case 106:
      return (reader.readStringList(offset) ?? []) as P;
    case 107:
      return (reader.readBool(offset)) as P;
    case 108:
      return (reader.readStringList(offset) ?? []) as P;
    case 109:
      return (reader.readString(offset)) as P;
    case 110:
      return (reader.readString(offset)) as P;
    case 111:
      return (reader.readString(offset)) as P;
    case 112:
      return (reader.readLong(offset)) as P;
    case 113:
      return (reader.readBool(offset)) as P;
    case 114:
      return (reader.readDouble(offset)) as P;
    case 115:
      return (reader.readStringOrNull(offset)) as P;
    case 116:
      return (reader.readDouble(offset)) as P;
    case 117:
      return (reader.readStringList(offset) ?? []) as P;
    case 118:
      return (reader.readDouble(offset)) as P;
    case 119:
      return (reader.readStringOrNull(offset)) as P;
    case 120:
      return (reader.readBool(offset)) as P;
    case 121:
      return (reader.readBoolOrNull(offset)) as P;
    case 122:
      return (reader.readBool(offset)) as P;
    case 123:
      return (reader.readBool(offset)) as P;
    case 124:
      return (reader.readBool(offset)) as P;
    case 125:
      return (reader.readBoolOrNull(offset)) as P;
    case 126:
      return (reader.readLong(offset)) as P;
    case 127:
      return (reader.readDouble(offset)) as P;
    case 128:
      return (reader.readStringOrNull(offset)) as P;
    case 129:
      return (reader.readBool(offset)) as P;
    case 130:
      return (reader.readBool(offset)) as P;
    case 131:
      return (reader.readString(offset)) as P;
    case 132:
      return (reader.readString(offset)) as P;
    case 133:
      return (reader.readBool(offset)) as P;
    case 134:
      return (reader.readBool(offset)) as P;
    case 135:
      return (reader.readLongOrNull(offset)) as P;
    case 136:
      return (reader.readDoubleOrNull(offset)) as P;
    case 137:
      return (reader.readBool(offset)) as P;
    case 138:
      return (reader.readBool(offset)) as P;
    case 139:
      return (reader.readDoubleOrNull(offset)) as P;
    case 140:
      return (reader.readDoubleOrNull(offset)) as P;
    case 141:
      return (reader.readDoubleOrNull(offset)) as P;
    case 142:
      return (reader.readLongOrNull(offset)) as P;
    case 143:
      return (reader.readDoubleOrNull(offset)) as P;
    case 144:
      return (reader.readBool(offset)) as P;
    case 145:
      return (reader.readDoubleOrNull(offset)) as P;
    case 146:
      return (reader.readDoubleOrNull(offset)) as P;
    case 147:
      return (reader.readDoubleOrNull(offset)) as P;
    case 148:
      return (reader.readLongOrNull(offset)) as P;
    case 149:
      return (reader.readLongOrNull(offset)) as P;
    case 150:
      return (reader.readLongOrNull(offset)) as P;
    case 151:
      return (reader.readLongOrNull(offset)) as P;
    case 152:
      return (reader.readLongOrNull(offset)) as P;
    case 153:
      return (reader.readLongOrNull(offset)) as P;
    case 154:
      return (reader.readLongOrNull(offset)) as P;
    case 155:
      return (reader.readLong(offset)) as P;
    case 156:
      return (reader.readBool(offset)) as P;
    case 157:
      return (reader.readBool(offset)) as P;
    case 158:
      return (reader.readBool(offset)) as P;
    case 159:
      return (reader.readBool(offset)) as P;
    case 160:
      return (reader.readBool(offset)) as P;
    case 161:
      return (reader.readBool(offset)) as P;
    case 162:
      return (reader.readString(offset)) as P;
    case 163:
      return (reader.readBool(offset)) as P;
    case 164:
      return (reader.readBool(offset)) as P;
    case 165:
      return (reader.readDouble(offset)) as P;
    case 166:
      return (reader.readBool(offset)) as P;
    case 167:
      return (reader.readBool(offset)) as P;
    case 168:
      return (reader.readBool(offset)) as P;
    case 169:
      return (reader.readBool(offset)) as P;
    case 170:
      return (reader.readBool(offset)) as P;
    case 171:
      return (reader.readBool(offset)) as P;
    case 172:
      return (reader.readBoolOrNull(offset)) as P;
    case 173:
      return (reader.readBool(offset)) as P;
    case 174:
      return (reader.readBool(offset)) as P;
    case 175:
      return (reader.readBool(offset)) as P;
    case 176:
      return (reader.readBool(offset)) as P;
    case 177:
      return (reader.readBool(offset)) as P;
    case 178:
      return (reader.readBoolOrNull(offset)) as P;
    case 179:
      return (reader.readBool(offset)) as P;
    case 180:
      return (reader.readDouble(offset)) as P;
    case 181:
      return (reader.readBool(offset)) as P;
    case 182:
      return (reader.readLong(offset)) as P;
    case 183:
      return (reader.readBool(offset)) as P;
    case 184:
      return (reader.readBool(offset)) as P;
    case 185:
      return (reader.readDouble(offset)) as P;
    case 186:
      return (reader.readBool(offset)) as P;
    case 187:
      return (reader.readBool(offset)) as P;
    case 188:
      return (reader.readBool(offset)) as P;
    case 189:
      return (reader.readBool(offset)) as P;
    case 190:
      return (reader.readString(offset)) as P;
    case 191:
      return (reader.readString(offset)) as P;
    case 192:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _appSettingsGetId(AppSettings object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _appSettingsGetLinks(AppSettings object) {
  return [];
}

void _appSettingsAttach(
  IsarCollection<dynamic> col,
  Id id,
  AppSettings object,
) {
  object.id = id;
}

extension AppSettingsQueryWhereSort
    on QueryBuilder<AppSettings, AppSettings, QWhere> {
  QueryBuilder<AppSettings, AppSettings, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AppSettingsQueryWhere
    on QueryBuilder<AppSettings, AppSettings, QWhereClause> {
  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AppSettingsQueryFilter
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {
  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentColorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'accentColor', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentColorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'accentColor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentColorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'accentColor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentColorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'accentColor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'accentVibrancy'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'accentVibrancy'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'accentVibrancy',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'accentVibrancy',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'accentVibrancy',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  accentVibrancyBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'accentVibrancy',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsFontWeightDeltaEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'activeLyricsFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsFontWeightDeltaGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'activeLyricsFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsFontWeightDeltaLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'activeLyricsFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsFontWeightDeltaBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'activeLyricsFontWeightDelta',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'activeLyricsIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'activeLyricsIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'activeLyricsIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'activeLyricsIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  activeLyricsIntensityDefaultMigratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'activeLyricsIntensityDefaultMigrated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  albumSortOptionIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'albumSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  albumSortOptionIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'albumSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  albumSortOptionIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'albumSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  albumSortOptionIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'albumSortOptionIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  alwaysBlurSheetsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'alwaysBlurSheets', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  ambientColorBackgroundEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ambientColorBackground',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  animateBackgroundGradientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'animateBackgroundGradient',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  animatePlayerGradientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'animatePlayerGradient',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'appBlurStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'appBlurStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'appBlurStylePref',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'appBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'appBlurStylePref',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'appBlurStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  appBlurStylePrefIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'appBlurStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artistGroupByAlbumEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artistGroupByAlbum', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artistSortOptionIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artistSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artistSortOptionIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artistSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artistSortOptionIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artistSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artistSortOptionIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artistSortOptionIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artworkVisualizer'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artworkVisualizer'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'artworkVisualizer', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artworkVisualizer',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artworkVisualizer',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artworkVisualizer',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artworkVisualizerColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artworkVisualizerColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artworkVisualizerColors',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artworkVisualizerColors',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artworkVisualizerColors',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerColorsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artworkVisualizerColors',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artworkVisualizerIntensity'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'artworkVisualizerIntensity',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artworkVisualizerIntensity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artworkVisualizerIntensity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artworkVisualizerIntensity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerIntensityBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artworkVisualizerIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'artworkVisualizerSyncMs'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'artworkVisualizerSyncMs'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'artworkVisualizerSyncMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'artworkVisualizerSyncMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'artworkVisualizerSyncMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  artworkVisualizerSyncMsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'artworkVisualizerSyncMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioBackCacheSizeMBEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'audioBackCacheSizeMB',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioBackCacheSizeMBGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'audioBackCacheSizeMB',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioBackCacheSizeMBLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'audioBackCacheSizeMB',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioBackCacheSizeMBBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'audioBackCacheSizeMB',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSecsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'audioCacheSecs', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSecsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'audioCacheSecs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSecsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'audioCacheSecs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSecsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'audioCacheSecs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSizeMBEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'audioCacheSizeMB', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSizeMBGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'audioCacheSizeMB',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSizeMBLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'audioCacheSizeMB',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioCacheSizeMBBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'audioCacheSizeMB',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioFocusEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'audioFocus', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioFocusReleaseOnPauseEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'audioFocusReleaseOnPause',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioFocusRequestOnPlayEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'audioFocusRequestOnPlay',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioFocusRestartOnGainEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'audioFocusRestartOnGain',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  audioFocusStopOnOtherSessionEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'audioFocusStopOnOtherSession',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  autoLyricsFallbackEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'autoLyricsFallback', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  avatarDynamicColorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'avatarDynamicColor', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgBrightnessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'bgBrightness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgBrightnessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'bgBrightness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgBrightnessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'bgBrightness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgBrightnessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'bgBrightness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgOpacityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'bgOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgOpacityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'bgOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgOpacityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'bgOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bgOpacityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'bgOpacity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurMusicBarPrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'blurMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurMusicBarPrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'blurMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurMusicBarPrefEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'blurMusicBarPref', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurNavbarIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'blurNavbar'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurNavbarIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'blurNavbar'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurNavbarEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'blurNavbar', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  blurredArtworkForLyricsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'blurredArtworkForLyrics',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  cardAccentBackgroundEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cardAccentBackground',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  cardAccentColorsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cardAccentColors', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  cardBlackBackgroundEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cardBlackBackground', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  collectionSortOptionIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'collectionSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  collectionSortOptionIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'collectionSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  collectionSortOptionIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'collectionSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  collectionSortOptionIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'collectionSortOptionIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'customBackgroundImagePath'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'customBackgroundImagePath'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customBackgroundImagePath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'customBackgroundImagePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'customBackgroundImagePath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customBackgroundImagePath',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customBackgroundImagePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'customBackgroundImagePath',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontFamily',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'customFontFamily',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'customFontFamily',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'customFontFamily', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'customFontFamily', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'customFontFamilyLyrics'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'customFontFamilyLyrics'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontFamilyLyrics',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'customFontFamilyLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'customFontFamilyLyrics',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'customFontFamilyLyrics', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontFamilyLyricsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'customFontFamilyLyrics',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'customFontWeight', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontWeight',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontWeight',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontWeight',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightDeltaEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightDeltaGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightDeltaLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontWeightDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightDeltaBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontWeightDelta',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontWeightLyrics',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'customFontWeightLyrics',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'customFontWeightLyrics',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'customFontWeightLyrics', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'customFontWeightLyrics',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsDeltaEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'customFontWeightLyricsDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsDeltaGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'customFontWeightLyricsDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsDeltaLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'customFontWeightLyricsDelta',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  customFontWeightLyricsDeltaBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'customFontWeightLyricsDelta',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  darkThemeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'darkTheme', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopBackgroundDarknessEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'desktopBackgroundDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopBackgroundDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'desktopBackgroundDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopBackgroundDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'desktopBackgroundDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopBackgroundDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'desktopBackgroundDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopSidebarNavIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'desktopSidebarNav'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopSidebarNavIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'desktopSidebarNav'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopSidebarNavEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'desktopSidebarNav', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopUiScaleEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'desktopUiScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopUiScaleGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'desktopUiScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopUiScaleLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'desktopUiScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  desktopUiScaleBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'desktopUiScale',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  disableAnimatedDurationEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'disableAnimatedDuration',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  disableBlurEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'disableBlur', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  disableHapticsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'disableHaptics', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  disableSquiggleEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'disableSquiggle', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  downloadArtworkEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'downloadArtwork', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  dynamicAccentColorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dynamicAccentColor', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  dynamicColorActiveLyricsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dynamicColorActiveLyrics',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  dynamicLyricsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dynamicLyrics', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enableAudioCacheEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'enableAudioCache', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enableDynamicThemingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'enableDynamicTheming',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enableInternetEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'enableInternet', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enableLyricsGradientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'enableLyricsGradient',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enablePlayerGradientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'enablePlayerGradient',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  enableSlideGestureEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'enableSlideGesture', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  equalizerEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'equalizerEnabled', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  equalizerGlobalModeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'equalizerGlobalMode', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  exclusiveHardwareModeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'exclusiveHardwareMode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  fadePlayPauseStopEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fadePlayPauseStop', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  firstTimeEqualizerEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'firstTimeEqualizer', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  forceHighRefreshRateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'forceHighRefreshRate'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  forceHighRefreshRateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'forceHighRefreshRate'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  forceHighRefreshRateEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'forceHighRefreshRate',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  frostedMusicBarPrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'frostedMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  frostedMusicBarPrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'frostedMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  frostedMusicBarPrefEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'frostedMusicBarPref', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  frostedNavbarEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'frostedNavbar', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  fullAccentColorsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fullAccentColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  fullAccentColorsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fullAccentColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  fullAccentColorsEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fullAccentColors', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  genreSortOptionIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'genreSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  genreSortOptionIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'genreSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  genreSortOptionIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'genreSortOptionIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  genreSortOptionIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'genreSortOptionIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'globalEqualizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'globalEqualizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'globalEqualizerGains',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'globalEqualizerGains',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'globalEqualizerGains',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'globalEqualizerGains', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'globalEqualizerGains', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'globalEqualizerGains',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'globalEqualizerGains',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  globalEqualizerGainsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'globalEqualizerGains',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  hapticStrengthEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hapticStrength', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  hapticStrengthGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hapticStrength',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  hapticStrengthLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hapticStrength',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  hapticStrengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hapticStrength',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  headerBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'headerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  headerBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'headerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  headerBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'headerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  headerBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'headerBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeDarknessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'homeDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'homeDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'homeDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'homeDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeRedesignV1EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'homeRedesignV1', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'homeSectionOrder',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'homeSectionOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'homeSectionOrder',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'homeSectionOrder', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'homeSectionOrder', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'homeSectionOrder', length, true, length, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'homeSectionOrder', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'homeSectionOrder', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'homeSectionOrder', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'homeSectionOrder',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  homeSectionOrderLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'homeSectionOrder',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'inactiveLyricsOpacity'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'inactiveLyricsOpacity'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'inactiveLyricsOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'inactiveLyricsOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'inactiveLyricsOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  inactiveLyricsOpacityBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'inactiveLyricsOpacity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  includeSystemAndMessagingAudioEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'includeSystemAndMessagingAudio',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  infiniteTabSwipeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'infiniteTabSwipe', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepBackgroundGradientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'keepBackgroundGradient',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepScreenAwakeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'keepScreenAwake'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepScreenAwakeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'keepScreenAwake'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepScreenAwakeEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'keepScreenAwake', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepSongProgressEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'keepSongProgress', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> languageEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> languageBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'language',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> languageMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'language',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'language', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  languageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'language', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastPlayedSongId'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPlayedSongId'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPlayedSongId', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPlayedSongId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPlayedSongId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPlayedSongIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPlayedSongId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPositionMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPositionMs', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPositionMsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPositionMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPositionMsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPositionMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastPositionMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPositionMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastQueueIndex', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastQueueIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastQueueIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastQueueIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastQueueSongIds', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastQueueSongIds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsElementLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastQueueSongIds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastQueueSongIds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastQueueSongIds', length, true, length, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastQueueSongIds', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastQueueSongIds', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastQueueSongIds', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lastQueueSongIds',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lastQueueSongIdsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lastQueueSongIds',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  letterSpacingPercentEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'letterSpacingPercent',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  letterSpacingPercentGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'letterSpacingPercent',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  letterSpacingPercentLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'letterSpacingPercent',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  letterSpacingPercentBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'letterSpacingPercent',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryDarknessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'libraryDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'libraryDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'libraryDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'libraryDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'libraryFolders',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'libraryFolders',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'libraryFolders',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'libraryFolders', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'libraryFolders', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryFolders', length, true, length, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryFolders', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryFolders', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryFolders', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryFolders', length, include, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryFoldersLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'libraryFolders',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'libraryPins',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'libraryPins',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'libraryPins',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'libraryPins', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'libraryPins', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryPins', length, true, length, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryPins', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryPins', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryPins', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'libraryPins', length, include, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  libraryPinsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'libraryPins',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  likeCelebrationAnimationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'likeCelebrationAnimation'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  likeCelebrationAnimationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'likeCelebrationAnimation'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  likeCelebrationAnimationEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'likeCelebrationAnimation',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsAlignment',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsAlignment',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsAlignment',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsAlignment', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsAlignmentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsAlignment', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsDarknessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsFontScaleEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsFontScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsFontScaleGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsFontScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsFontScaleLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsFontScale',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsFontScaleBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsFontScale',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsGestureTutorialSeenEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsGestureTutorialSeen',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsItalicEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsItalic', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsLineSpacingEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsLineSpacing',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsLineSpacingGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsLineSpacing',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsLineSpacingLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsLineSpacing',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsLineSpacingBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsLineSpacing',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsNoLineGroupingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsNoLineGrouping',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetEarlierMigratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsOffsetEarlierMigrated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsOffsetMs', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetMsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsOffsetMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetMsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsOffsetMs',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsOffsetMs',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOffsetPerSongMigratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsOffsetPerSongMigrated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsOwnBackgroundEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsOwnBackground', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsProvider',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsProvider',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsProvider',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsProvider', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsProvider', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsProviderOrder',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsProviderOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsProviderOrder',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsProviderOrder', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'lyricsProviderOrder',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProviderOrder',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProviderOrder', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProviderOrder', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProviderOrder', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProviderOrder',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderOrderLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProviderOrder',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProviderWordSyncMigratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsProviderWordSyncMigrated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsProvidersOff',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsProvidersOff',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsProvidersOff',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsProvidersOff', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsProvidersOff', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProvidersOff',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProvidersOff', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProvidersOff', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lyricsProvidersOff', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProvidersOff',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsProvidersOffLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'lyricsProvidersOff',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsStyle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsStyle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsStyleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsSyncStyle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsSyncStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsSyncStyle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsSyncStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsSyncStyleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsSyncStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsTextCase',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lyricsTextCase',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lyricsTextCase',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lyricsTextCase', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsTextCaseIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lyricsTextCase', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsWeightOverrideEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lyricsWeightOverride',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsWeightOverrideGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lyricsWeightOverride',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsWeightOverrideLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lyricsWeightOverride',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  lyricsWeightOverrideBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lyricsWeightOverride',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  m3StyledIconsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'm3StyledIcons', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'musicBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'musicBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'musicBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'musicBarBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'musicBarStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'musicBarStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'musicBarStylePref',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'musicBarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'musicBarStylePref',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'musicBarStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicBarStylePrefIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'musicBarStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicDarknessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'musicDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'musicDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'musicDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  musicDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'musicDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'navTabOrder',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'navTabOrder',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'navTabOrder',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'navTabOrder', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'navTabOrder', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'navTabOrder', length, true, length, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'navTabOrder', 0, true, 0, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'navTabOrder', 0, false, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'navTabOrder', 0, true, length, include);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'navTabOrder', length, include, 999999, true);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navTabOrderLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'navTabOrder',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'navbarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'navbarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'navbarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'navbarBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'navbarStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'navbarStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'navbarStylePref',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'navbarStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'navbarStylePref',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'navbarStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  navbarStylePrefIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'navbarStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  newNavbarEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'newNavbar', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pageHeaderBlurPrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'pageHeaderBlurPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pageHeaderBlurPrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'pageHeaderBlurPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pageHeaderBlurPrefEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pageHeaderBlurPref', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pauseOnDuckEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pauseOnDuck', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  permanentAudioFocusChangeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'permanentAudioFocusChange',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  persistQueueEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'persistQueue', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pillMusicBarPrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'pillMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pillMusicBarPrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'pillMusicBarPref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  pillMusicBarPrefEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pillMusicBarPref', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playPauseStopFadeLengthEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playPauseStopFadeLength',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playPauseStopFadeLengthGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playPauseStopFadeLength',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playPauseStopFadeLengthLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playPauseStopFadeLength',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playPauseStopFadeLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playPauseStopFadeLength',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'playerBlurStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'playerBlurStylePref'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerBlurStylePref',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'playerBlurStylePref',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'playerBlurStylePref',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerBlurStylePref', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerBlurStylePrefIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'playerBlurStylePref',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerDynamicBackgroundEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerDynamicBackground',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerLyricLine', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerLyricLineTransition',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'playerLyricLineTransition',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'playerLyricLineTransition',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerLyricLineTransition',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerLyricLineTransitionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'playerLyricLineTransition',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerStyle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'playerStyle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'playerStyle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'playerStyle', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleAccentEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerStyleAccent', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerStyleBlurEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerStyleBlur', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressBarDesign'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressBarDesign'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'progressBarDesign', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressBarDesign',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressBarDesign',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarDesignBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressBarDesign',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressBarThickness'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressBarThickness'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressBarThickness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressBarThickness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressBarThickness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressBarThicknessBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressBarThickness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressFreezeWhenPausedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressFreezeWhenPaused',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressGrowThumbOnDragEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressGrowThumbOnDrag',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressInactiveOpacity'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressInactiveOpacity'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressInactiveOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressInactiveOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressInactiveOpacity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressInactiveOpacityBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressInactiveOpacity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressThumbGap'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressThumbGap'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressThumbGap',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressThumbGap',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressThumbGap',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbGapBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressThumbGap',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressThumbHeight'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressThumbHeight'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressThumbHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressThumbHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressThumbHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbHeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressThumbHeight',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressThumbStyle'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressThumbStyle'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'progressThumbStyle', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressThumbStyle',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressThumbStyle',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbStyleBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressThumbStyle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressThumbWidth'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressThumbWidth'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressThumbWidth',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressThumbWidth',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressThumbWidth',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressThumbWidthBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressThumbWidth',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveFromStartEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressWaveFromStart',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressWaveHeight'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressWaveHeight'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressWaveHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressWaveHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressWaveHeight',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveHeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressWaveHeight',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressWaveLength'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressWaveLength'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressWaveLength',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressWaveLength',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressWaveLength',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveLengthBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressWaveLength',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'progressWaveSpeed'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'progressWaveSpeed'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'progressWaveSpeed',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progressWaveSpeed',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progressWaveSpeed',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  progressWaveSpeedBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progressWaveSpeed',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeColors'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeColors', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeColors',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeColors',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeColorsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeColors',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeFields'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeFields'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeFields', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeFields',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeFields',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeFieldsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeFields',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeIcon'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeIcon'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeIcon', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeIcon',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeIcon',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeIconBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeIcon',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeLayout'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeLayout'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeLayout', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeLayout',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeLayout',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLayoutBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeLayout',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeLook'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeLook'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeLook', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeLook',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeLook',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeLookBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeLook',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeSeparator'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeSeparator'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'qualityBadgeSeparator',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeSeparator',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeSeparator',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeSeparatorBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeSeparator',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'qualityBadgeShape'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'qualityBadgeShape'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'qualityBadgeShape', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'qualityBadgeShape',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'qualityBadgeShape',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  qualityBadgeShapeBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'qualityBadgeShape',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  repeatModeEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'repeatMode', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  repeatModeGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'repeatMode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  repeatModeLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'repeatMode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  repeatModeBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'repeatMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  resumeAfterCallEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'resumeAfterCall', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  resumeOnBluetoothConnectEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'resumeOnBluetoothConnect',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  resumeOnStartEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'resumeOnStart', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  saveDynamicColorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saveDynamicColor', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  searchPlaysOnlySongEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'searchPlaysOnlySong', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  segmentedUtilityButtonsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'segmentedUtilityButtons',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'selectedAvatarAsset',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'selectedAvatarAsset',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'selectedAvatarAsset',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'selectedAvatarAsset', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  selectedAvatarAssetIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'selectedAvatarAsset',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  settingsV2EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'settingsV2', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  settingsV3EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'settingsV3', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sheetBlurIntensityEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'sheetBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sheetBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sheetBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sheetBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sheetBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sheetBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sheetBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showAlbumInQuickPicksEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showAlbumInQuickPicks',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showAlbumNextToArtistEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showAlbumNextToArtist',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHeaderProfilePhotoEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showHeaderProfilePhoto',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomeAlbumsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showHomeAlbums', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomeArtistsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showHomeArtists', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomeGenresEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showHomeGenres', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomePlaylistsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'showHomePlaylists'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomePlaylistsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'showHomePlaylists'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomePlaylistsEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showHomePlaylists', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showHomeRecentEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showHomeRecent', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showLyricsRomanizationEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showLyricsRomanization',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showLyricsTranslationEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showLyricsTranslation',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showPerformanceOptimizerEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'showPerformanceOptimizer',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showQualityBadgeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showQualityBadge', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showRemainingTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'showRemainingTime'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showRemainingTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'showRemainingTime'),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  showRemainingTimeEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'showRemainingTime', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> shuffleEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'shuffle', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  songsDarknessEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'songsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  songsDarknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'songsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  songsDarknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'songsDarkness',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  songsDarknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'songsDarkness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sortAscendingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sortAscending', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sortStrategyIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sortStrategyIndex', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sortStrategyIndexGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sortStrategyIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sortStrategyIndexLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sortStrategyIndex',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  sortStrategyIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sortStrategyIndex',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  stackSansDefaultMigratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'stackSansDefaultMigrated',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  statusBarBlurEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'statusBarBlur', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  statusBarBlurIntensityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'statusBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  statusBarBlurIntensityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'statusBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  statusBarBlurIntensityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'statusBarBlurIntensity',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  statusBarBlurIntensityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'statusBarBlurIntensity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  stopOnTaskRemovedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stopOnTaskRemoved', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  swipeToSwitchTabsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'swipeToSwitchTabs', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  useNewFontEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'useNewFont', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  useNewFontLyricsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'useNewFontLyrics', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> userNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> userNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> userNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userName', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userName', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userPhotoPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userPhotoPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userPhotoPath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userPhotoPath', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  userPhotoPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userPhotoPath', value: ''),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> volumeEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'volume',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  volumeGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'volume',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> volumeLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'volume',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> volumeBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'volume',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }
}

extension AppSettingsQueryObject
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {}

extension AppSettingsQueryLinks
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {}

extension AppSettingsQuerySortBy
    on QueryBuilder<AppSettings, AppSettings, QSortBy> {
  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAccentColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAccentVibrancy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentVibrancy', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAccentVibrancyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentVibrancy', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsFontWeightDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsFontWeightDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsFontWeightDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsIntensityDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensityDefaultMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByActiveLyricsIntensityDefaultMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'activeLyricsIntensityDefaultMigrated',
        Sort.desc,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAlbumSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAlbumSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAlwaysBlurSheets() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'alwaysBlurSheets', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAlwaysBlurSheetsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'alwaysBlurSheets', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAmbientColorBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ambientColorBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAmbientColorBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ambientColorBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAnimateBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animateBackgroundGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAnimateBackgroundGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animateBackgroundGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAnimatePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animatePlayerGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAnimatePlayerGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animatePlayerGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAppBlurStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'appBlurStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAppBlurStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'appBlurStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtistGroupByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistGroupByAlbum', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtistGroupByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistGroupByAlbum', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtistSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtistSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerSyncMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerSyncMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByArtworkVisualizerSyncMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerSyncMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioBackCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioBackCacheSizeMB', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioBackCacheSizeMBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioBackCacheSizeMB', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAudioCacheSecs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSecs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioCacheSecsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSecs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSizeMB', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioCacheSizeMBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSizeMB', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAudioFocus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocus', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByAudioFocusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocus', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusReleaseOnPause() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusReleaseOnPause', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusReleaseOnPauseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusReleaseOnPause', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusRequestOnPlay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRequestOnPlay', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusRequestOnPlayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRequestOnPlay', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusRestartOnGain() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRestartOnGain', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusRestartOnGainDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRestartOnGain', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusStopOnOtherSession() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusStopOnOtherSession', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAudioFocusStopOnOtherSessionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusStopOnOtherSession', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAutoLyricsFallback() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoLyricsFallback', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAutoLyricsFallbackDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoLyricsFallback', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAvatarDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarDynamicColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByAvatarDynamicColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarDynamicColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBgBrightness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgBrightness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBgBrightnessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgBrightness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBgOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBgOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBlurMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBlurMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBlurNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBlurNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBlurredArtworkForLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurredArtworkForLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBlurredArtworkForLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurredArtworkForLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardAccentBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardAccentBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardAccentColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardBlackBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardBlackBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCardBlackBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardBlackBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCollectionSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'collectionSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCollectionSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'collectionSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomBackgroundImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customBackgroundImagePath', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomBackgroundImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customBackgroundImagePath', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontFamily() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamily', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontFamilyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamily', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontFamilyLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamilyLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontFamilyLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamilyLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightLyricsDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyricsDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByCustomFontWeightLyricsDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyricsDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDarkTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'darkTheme', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDarkThemeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'darkTheme', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDesktopBackgroundDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopBackgroundDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDesktopBackgroundDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopBackgroundDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDesktopSidebarNav() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopSidebarNav', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDesktopSidebarNavDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopSidebarNav', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDesktopUiScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopUiScale', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDesktopUiScaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopUiScale', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDisableAnimatedDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableAnimatedDuration', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDisableAnimatedDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableAnimatedDuration', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDisableBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDisableBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDisableHaptics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableHaptics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDisableHapticsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableHaptics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDisableSquiggle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableSquiggle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDisableSquiggleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableSquiggle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDownloadArtwork() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'downloadArtwork', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDownloadArtworkDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'downloadArtwork', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDynamicAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicAccentColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDynamicAccentColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicAccentColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDynamicColorActiveLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicColorActiveLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDynamicColorActiveLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicColorActiveLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDynamicLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDynamicLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableAudioCache() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableAudioCache', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableAudioCacheDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableAudioCache', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableDynamicTheming() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableDynamicTheming', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableDynamicThemingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableDynamicTheming', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByEnableInternet() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableInternet', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableInternetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableInternet', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableLyricsGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableLyricsGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableLyricsGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableLyricsGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnablePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enablePlayerGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnablePlayerGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enablePlayerGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableSlideGesture() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableSlideGesture', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEnableSlideGestureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableSlideGesture', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEqualizerEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerEnabled', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEqualizerEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerEnabled', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEqualizerGlobalMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerGlobalMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByEqualizerGlobalModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerGlobalMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByExclusiveHardwareMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exclusiveHardwareMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByExclusiveHardwareModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exclusiveHardwareMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFadePlayPauseStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fadePlayPauseStop', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFadePlayPauseStopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fadePlayPauseStop', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFirstTimeEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstTimeEqualizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFirstTimeEqualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstTimeEqualizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByForceHighRefreshRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'forceHighRefreshRate', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByForceHighRefreshRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'forceHighRefreshRate', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFrostedMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFrostedMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByFrostedNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFrostedNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFullAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fullAccentColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByFullAccentColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fullAccentColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByGenreSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genreSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByGenreSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genreSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByHapticStrength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hapticStrength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByHapticStrengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hapticStrength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByHeaderBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headerBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByHeaderBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headerBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByHomeDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByHomeDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByHomeRedesignV1() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeRedesignV1', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByHomeRedesignV1Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeRedesignV1', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByInactiveLyricsOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inactiveLyricsOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByInactiveLyricsOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inactiveLyricsOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByIncludeSystemAndMessagingAudio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'includeSystemAndMessagingAudio', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByIncludeSystemAndMessagingAudioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'includeSystemAndMessagingAudio', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByInfiniteTabSwipe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infiniteTabSwipe', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByInfiniteTabSwipeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infiniteTabSwipe', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepBackgroundGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepBackgroundGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepBackgroundGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByKeepScreenAwake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepScreenAwake', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepScreenAwakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepScreenAwake', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepSongProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepSongProgress', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepSongProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepSongProgress', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLastPlayedSongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayedSongId', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLastPlayedSongIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayedSongId', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLastPositionMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLastQueueIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastQueueIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLastQueueIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastQueueIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLetterSpacingPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'letterSpacingPercent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLetterSpacingPercentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'letterSpacingPercent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLibraryDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'libraryDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLibraryDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'libraryDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLikeCelebrationAnimation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'likeCelebrationAnimation', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLikeCelebrationAnimationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'likeCelebrationAnimation', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsAlignment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsAlignment', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsAlignmentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsAlignment', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsFontScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsFontScale', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsFontScaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsFontScale', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsGestureTutorialSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsGestureTutorialSeen', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsGestureTutorialSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsGestureTutorialSeen', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsItalic() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsItalic', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsItalicDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsItalic', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsLineSpacing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsLineSpacing', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsLineSpacingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsLineSpacing', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsNoLineGrouping() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsNoLineGrouping', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsNoLineGroupingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsNoLineGrouping', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOffsetEarlierMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetEarlierMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOffsetEarlierMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetEarlierMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOffsetMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOffsetPerSongMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetPerSongMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOffsetPerSongMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetPerSongMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOwnBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOwnBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsOwnBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOwnBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsProvider() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProvider', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsProviderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProvider', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsProviderWordSyncMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProviderWordSyncMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsProviderWordSyncMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProviderWordSyncMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsSyncStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsSyncStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsSyncStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsSyncStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByLyricsTextCase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsTextCase', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsTextCaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsTextCase', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsWeightOverride() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsWeightOverride', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByLyricsWeightOverrideDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsWeightOverride', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByM3StyledIcons() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'm3StyledIcons', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByM3StyledIconsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'm3StyledIcons', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByMusicBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByMusicBarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByMusicBarStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByMusicBarStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByMusicDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByMusicDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByNavbarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByNavbarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByNavbarStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByNavbarStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByNewNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'newNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByNewNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'newNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPageHeaderBlurPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pageHeaderBlurPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPageHeaderBlurPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pageHeaderBlurPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPauseOnDuck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pauseOnDuck', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPauseOnDuckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pauseOnDuck', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPermanentAudioFocusChange() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permanentAudioFocusChange', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPermanentAudioFocusChangeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permanentAudioFocusChange', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPersistQueue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'persistQueue', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPersistQueueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'persistQueue', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPillMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pillMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPillMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pillMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayPauseStopFadeLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playPauseStopFadeLength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayPauseStopFadeLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playPauseStopFadeLength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerBlurStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerBlurStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerDynamicBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerDynamicBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerDynamicBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerDynamicBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPlayerLyricLine() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLine', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerLyricLineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLine', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerLyricLineTransition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLineTransition', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerLyricLineTransitionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLineTransition', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPlayerStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPlayerStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerStyleAccent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleAccent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerStyleAccentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleAccent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPlayerStyleBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerStyleBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressBarDesign() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarDesign', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressBarDesignDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarDesign', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressBarThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarThickness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressBarThicknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarThickness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressFreezeWhenPaused() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressFreezeWhenPaused', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressFreezeWhenPausedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressFreezeWhenPaused', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressGrowThumbOnDrag() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressGrowThumbOnDrag', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressGrowThumbOnDragDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressGrowThumbOnDrag', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressInactiveOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressInactiveOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressInactiveOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressInactiveOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbGap() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbGap', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbGapDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbGap', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbHeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbHeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbWidth', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressThumbWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbWidth', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveFromStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveFromStart', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveFromStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveFromStart', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveHeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveHeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveLength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveLength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveSpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveSpeed', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByProgressWaveSpeedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveSpeed', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeFields() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeFields', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeFieldsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeFields', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeIcon() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeIcon', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeIconDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeIcon', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeLayout() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLayout', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeLayoutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLayout', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeLook() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLook', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeLookDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLook', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeSeparator() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeSeparator', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeSeparatorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeSeparator', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeShape() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeShape', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByQualityBadgeShapeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeShape', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByRepeatMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeatMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByRepeatModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeatMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByResumeAfterCall() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeAfterCall', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByResumeAfterCallDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeAfterCall', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByResumeOnBluetoothConnect() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnBluetoothConnect', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByResumeOnBluetoothConnectDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnBluetoothConnect', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByResumeOnStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnStart', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByResumeOnStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnStart', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySaveDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saveDynamicColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySaveDynamicColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saveDynamicColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySearchPlaysOnlySong() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchPlaysOnlySong', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySearchPlaysOnlySongDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchPlaysOnlySong', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySegmentedUtilityButtons() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'segmentedUtilityButtons', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySegmentedUtilityButtonsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'segmentedUtilityButtons', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySelectedAvatarAsset() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAvatarAsset', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySelectedAvatarAssetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAvatarAsset', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySettingsV2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV2', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySettingsV2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV2', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySettingsV3() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV3', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySettingsV3Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV3', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySheetBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sheetBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySheetBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sheetBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowAlbumInQuickPicks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumInQuickPicks', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowAlbumInQuickPicksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumInQuickPicks', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowAlbumNextToArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumNextToArtist', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowAlbumNextToArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumNextToArtist', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHeaderProfilePhoto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHeaderProfilePhoto', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHeaderProfilePhotoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHeaderProfilePhoto', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShowHomeAlbums() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeAlbums', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomeAlbumsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeAlbums', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShowHomeArtists() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeArtists', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomeArtistsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeArtists', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShowHomeGenres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeGenres', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomeGenresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeGenres', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomePlaylists() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomePlaylists', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomePlaylistsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomePlaylists', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShowHomeRecent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeRecent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowHomeRecentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeRecent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowLyricsRomanization() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsRomanization', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowLyricsRomanizationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsRomanization', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowLyricsTranslation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsTranslation', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowLyricsTranslationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsTranslation', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowPerformanceOptimizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showPerformanceOptimizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowPerformanceOptimizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showPerformanceOptimizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowQualityBadge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQualityBadge', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowQualityBadgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQualityBadge', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowRemainingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showRemainingTime', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByShowRemainingTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showRemainingTime', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShuffle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shuffle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByShuffleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shuffle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySongsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songsDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySongsDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songsDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortBySortAscending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortAscending', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySortAscendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortAscending', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySortStrategyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortStrategyIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySortStrategyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortStrategyIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStackSansDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stackSansDefaultMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStackSansDefaultMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stackSansDefaultMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByStatusBarBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStatusBarBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStatusBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStatusBarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStopOnTaskRemoved() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stopOnTaskRemoved', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByStopOnTaskRemovedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stopOnTaskRemoved', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySwipeToSwitchTabs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'swipeToSwitchTabs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortBySwipeToSwitchTabsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'swipeToSwitchTabs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByUseNewFont() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFont', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByUseNewFontDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFont', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByUseNewFontLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFontLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByUseNewFontLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFontLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByUserPhotoPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhotoPath', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByUserPhotoPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhotoPath', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByVolume() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'volume', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByVolumeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'volume', Sort.desc);
    });
  }
}

extension AppSettingsQuerySortThenBy
    on QueryBuilder<AppSettings, AppSettings, QSortThenBy> {
  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAccentColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAccentVibrancy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentVibrancy', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAccentVibrancyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'accentVibrancy', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsFontWeightDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsFontWeightDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsFontWeightDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsIntensityDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeLyricsIntensityDefaultMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByActiveLyricsIntensityDefaultMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'activeLyricsIntensityDefaultMigrated',
        Sort.desc,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAlbumSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAlbumSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAlwaysBlurSheets() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'alwaysBlurSheets', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAlwaysBlurSheetsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'alwaysBlurSheets', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAmbientColorBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ambientColorBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAmbientColorBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ambientColorBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAnimateBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animateBackgroundGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAnimateBackgroundGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animateBackgroundGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAnimatePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animatePlayerGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAnimatePlayerGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'animatePlayerGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAppBlurStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'appBlurStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAppBlurStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'appBlurStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtistGroupByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistGroupByAlbum', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtistGroupByAlbumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistGroupByAlbum', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtistSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtistSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artistSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerSyncMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerSyncMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByArtworkVisualizerSyncMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'artworkVisualizerSyncMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioBackCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioBackCacheSizeMB', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioBackCacheSizeMBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioBackCacheSizeMB', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAudioCacheSecs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSecs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioCacheSecsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSecs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSizeMB', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioCacheSizeMBDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioCacheSizeMB', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAudioFocus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocus', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByAudioFocusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocus', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusReleaseOnPause() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusReleaseOnPause', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusReleaseOnPauseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusReleaseOnPause', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusRequestOnPlay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRequestOnPlay', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusRequestOnPlayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRequestOnPlay', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusRestartOnGain() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRestartOnGain', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusRestartOnGainDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusRestartOnGain', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusStopOnOtherSession() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusStopOnOtherSession', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAudioFocusStopOnOtherSessionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioFocusStopOnOtherSession', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAutoLyricsFallback() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoLyricsFallback', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAutoLyricsFallbackDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoLyricsFallback', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAvatarDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarDynamicColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByAvatarDynamicColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarDynamicColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBgBrightness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgBrightness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBgBrightnessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgBrightness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBgOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBgOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBlurMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBlurMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBlurNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBlurNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBlurredArtworkForLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurredArtworkForLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBlurredArtworkForLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurredArtworkForLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardAccentBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardAccentBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardAccentColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardAccentColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardBlackBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardBlackBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCardBlackBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardBlackBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCollectionSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'collectionSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCollectionSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'collectionSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomBackgroundImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customBackgroundImagePath', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomBackgroundImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customBackgroundImagePath', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontFamily() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamily', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontFamilyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamily', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontFamilyLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamilyLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontFamilyLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontFamilyLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightLyricsDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyricsDelta', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByCustomFontWeightLyricsDeltaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customFontWeightLyricsDelta', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDarkTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'darkTheme', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDarkThemeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'darkTheme', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDesktopBackgroundDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopBackgroundDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDesktopBackgroundDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopBackgroundDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDesktopSidebarNav() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopSidebarNav', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDesktopSidebarNavDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopSidebarNav', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDesktopUiScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopUiScale', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDesktopUiScaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desktopUiScale', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDisableAnimatedDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableAnimatedDuration', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDisableAnimatedDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableAnimatedDuration', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDisableBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDisableBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDisableHaptics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableHaptics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDisableHapticsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableHaptics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDisableSquiggle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableSquiggle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDisableSquiggleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'disableSquiggle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDownloadArtwork() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'downloadArtwork', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDownloadArtworkDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'downloadArtwork', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDynamicAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicAccentColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDynamicAccentColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicAccentColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDynamicColorActiveLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicColorActiveLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDynamicColorActiveLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicColorActiveLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDynamicLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDynamicLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dynamicLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableAudioCache() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableAudioCache', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableAudioCacheDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableAudioCache', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableDynamicTheming() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableDynamicTheming', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableDynamicThemingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableDynamicTheming', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByEnableInternet() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableInternet', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableInternetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableInternet', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableLyricsGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableLyricsGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableLyricsGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableLyricsGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnablePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enablePlayerGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnablePlayerGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enablePlayerGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableSlideGesture() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableSlideGesture', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEnableSlideGestureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enableSlideGesture', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEqualizerEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerEnabled', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEqualizerEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerEnabled', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEqualizerGlobalMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerGlobalMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByEqualizerGlobalModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'equalizerGlobalMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByExclusiveHardwareMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exclusiveHardwareMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByExclusiveHardwareModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exclusiveHardwareMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFadePlayPauseStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fadePlayPauseStop', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFadePlayPauseStopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fadePlayPauseStop', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFirstTimeEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstTimeEqualizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFirstTimeEqualizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstTimeEqualizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByForceHighRefreshRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'forceHighRefreshRate', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByForceHighRefreshRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'forceHighRefreshRate', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFrostedMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFrostedMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByFrostedNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFrostedNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'frostedNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFullAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fullAccentColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByFullAccentColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fullAccentColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByGenreSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genreSortOptionIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByGenreSortOptionIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'genreSortOptionIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByHapticStrength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hapticStrength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByHapticStrengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hapticStrength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByHeaderBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headerBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByHeaderBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headerBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByHomeDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByHomeDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByHomeRedesignV1() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeRedesignV1', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByHomeRedesignV1Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'homeRedesignV1', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByInactiveLyricsOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inactiveLyricsOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByInactiveLyricsOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inactiveLyricsOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByIncludeSystemAndMessagingAudio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'includeSystemAndMessagingAudio', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByIncludeSystemAndMessagingAudioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'includeSystemAndMessagingAudio', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByInfiniteTabSwipe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infiniteTabSwipe', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByInfiniteTabSwipeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infiniteTabSwipe', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepBackgroundGradient', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepBackgroundGradientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepBackgroundGradient', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByKeepScreenAwake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepScreenAwake', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepScreenAwakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepScreenAwake', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepSongProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepSongProgress', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepSongProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepSongProgress', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLastPlayedSongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayedSongId', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLastPlayedSongIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPlayedSongId', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLastPositionMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPositionMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLastQueueIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastQueueIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLastQueueIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastQueueIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLetterSpacingPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'letterSpacingPercent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLetterSpacingPercentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'letterSpacingPercent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLibraryDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'libraryDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLibraryDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'libraryDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLikeCelebrationAnimation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'likeCelebrationAnimation', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLikeCelebrationAnimationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'likeCelebrationAnimation', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsAlignment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsAlignment', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsAlignmentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsAlignment', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsFontScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsFontScale', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsFontScaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsFontScale', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsGestureTutorialSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsGestureTutorialSeen', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsGestureTutorialSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsGestureTutorialSeen', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsItalic() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsItalic', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsItalicDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsItalic', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsLineSpacing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsLineSpacing', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsLineSpacingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsLineSpacing', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsNoLineGrouping() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsNoLineGrouping', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsNoLineGroupingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsNoLineGrouping', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOffsetEarlierMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetEarlierMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOffsetEarlierMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetEarlierMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOffsetMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetMs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOffsetPerSongMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetPerSongMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOffsetPerSongMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOffsetPerSongMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOwnBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOwnBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsOwnBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsOwnBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsProvider() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProvider', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsProviderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProvider', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsProviderWordSyncMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProviderWordSyncMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsProviderWordSyncMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsProviderWordSyncMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsSyncStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsSyncStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsSyncStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsSyncStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByLyricsTextCase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsTextCase', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsTextCaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsTextCase', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsWeightOverride() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsWeightOverride', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByLyricsWeightOverrideDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lyricsWeightOverride', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByM3StyledIcons() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'm3StyledIcons', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByM3StyledIconsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'm3StyledIcons', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByMusicBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByMusicBarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByMusicBarStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByMusicBarStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicBarStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByMusicDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByMusicDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'musicDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByNavbarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByNavbarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByNavbarStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByNavbarStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navbarStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByNewNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'newNavbar', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByNewNavbarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'newNavbar', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPageHeaderBlurPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pageHeaderBlurPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPageHeaderBlurPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pageHeaderBlurPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPauseOnDuck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pauseOnDuck', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPauseOnDuckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pauseOnDuck', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPermanentAudioFocusChange() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permanentAudioFocusChange', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPermanentAudioFocusChangeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permanentAudioFocusChange', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPersistQueue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'persistQueue', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPersistQueueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'persistQueue', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPillMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pillMusicBarPref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPillMusicBarPrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pillMusicBarPref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayPauseStopFadeLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playPauseStopFadeLength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayPauseStopFadeLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playPauseStopFadeLength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerBlurStylePref() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurStylePref', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerBlurStylePrefDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerBlurStylePref', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerDynamicBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerDynamicBackground', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerDynamicBackgroundDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerDynamicBackground', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPlayerLyricLine() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLine', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerLyricLineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLine', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerLyricLineTransition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLineTransition', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerLyricLineTransitionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerLyricLineTransition', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPlayerStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPlayerStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerStyleAccent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleAccent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerStyleAccentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleAccent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPlayerStyleBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerStyleBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerStyleBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressBarDesign() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarDesign', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressBarDesignDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarDesign', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressBarThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarThickness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressBarThicknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressBarThickness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressFreezeWhenPaused() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressFreezeWhenPaused', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressFreezeWhenPausedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressFreezeWhenPaused', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressGrowThumbOnDrag() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressGrowThumbOnDrag', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressGrowThumbOnDragDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressGrowThumbOnDrag', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressInactiveOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressInactiveOpacity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressInactiveOpacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressInactiveOpacity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbGap() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbGap', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbGapDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbGap', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbHeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbHeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbStyle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbStyle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbWidth', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressThumbWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressThumbWidth', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveFromStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveFromStart', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveFromStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveFromStart', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveHeight', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveHeight', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveLength', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveLength', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveSpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveSpeed', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByProgressWaveSpeedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progressWaveSpeed', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeColors', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeColorsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeColors', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeFields() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeFields', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeFieldsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeFields', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeIcon() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeIcon', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeIconDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeIcon', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeLayout() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLayout', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeLayoutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLayout', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeLook() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLook', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeLookDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeLook', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeSeparator() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeSeparator', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeSeparatorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeSeparator', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeShape() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeShape', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByQualityBadgeShapeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityBadgeShape', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByRepeatMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeatMode', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByRepeatModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeatMode', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByResumeAfterCall() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeAfterCall', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByResumeAfterCallDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeAfterCall', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByResumeOnBluetoothConnect() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnBluetoothConnect', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByResumeOnBluetoothConnectDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnBluetoothConnect', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByResumeOnStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnStart', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByResumeOnStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resumeOnStart', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySaveDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saveDynamicColor', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySaveDynamicColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saveDynamicColor', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySearchPlaysOnlySong() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchPlaysOnlySong', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySearchPlaysOnlySongDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchPlaysOnlySong', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySegmentedUtilityButtons() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'segmentedUtilityButtons', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySegmentedUtilityButtonsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'segmentedUtilityButtons', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySelectedAvatarAsset() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAvatarAsset', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySelectedAvatarAssetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAvatarAsset', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySettingsV2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV2', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySettingsV2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV2', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySettingsV3() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV3', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySettingsV3Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'settingsV3', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySheetBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sheetBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySheetBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sheetBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowAlbumInQuickPicks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumInQuickPicks', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowAlbumInQuickPicksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumInQuickPicks', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowAlbumNextToArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumNextToArtist', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowAlbumNextToArtistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showAlbumNextToArtist', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHeaderProfilePhoto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHeaderProfilePhoto', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHeaderProfilePhotoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHeaderProfilePhoto', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShowHomeAlbums() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeAlbums', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomeAlbumsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeAlbums', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShowHomeArtists() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeArtists', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomeArtistsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeArtists', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShowHomeGenres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeGenres', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomeGenresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeGenres', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomePlaylists() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomePlaylists', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomePlaylistsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomePlaylists', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShowHomeRecent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeRecent', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowHomeRecentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHomeRecent', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowLyricsRomanization() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsRomanization', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowLyricsRomanizationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsRomanization', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowLyricsTranslation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsTranslation', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowLyricsTranslationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showLyricsTranslation', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowPerformanceOptimizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showPerformanceOptimizer', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowPerformanceOptimizerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showPerformanceOptimizer', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowQualityBadge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQualityBadge', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowQualityBadgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQualityBadge', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowRemainingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showRemainingTime', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByShowRemainingTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showRemainingTime', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShuffle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shuffle', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByShuffleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shuffle', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySongsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songsDarkness', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySongsDarknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'songsDarkness', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenBySortAscending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortAscending', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySortAscendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortAscending', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySortStrategyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortStrategyIndex', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySortStrategyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sortStrategyIndex', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStackSansDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stackSansDefaultMigrated', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStackSansDefaultMigratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stackSansDefaultMigrated', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByStatusBarBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlur', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStatusBarBlurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlur', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStatusBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlurIntensity', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStatusBarBlurIntensityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusBarBlurIntensity', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStopOnTaskRemoved() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stopOnTaskRemoved', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByStopOnTaskRemovedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stopOnTaskRemoved', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySwipeToSwitchTabs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'swipeToSwitchTabs', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenBySwipeToSwitchTabsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'swipeToSwitchTabs', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByUseNewFont() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFont', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByUseNewFontDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFont', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByUseNewFontLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFontLyrics', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByUseNewFontLyricsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'useNewFontLyrics', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByUserPhotoPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhotoPath', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByUserPhotoPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhotoPath', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByVolume() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'volume', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByVolumeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'volume', Sort.desc);
    });
  }
}

extension AppSettingsQueryWhereDistinct
    on QueryBuilder<AppSettings, AppSettings, QDistinct> {
  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'accentColor');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByAccentVibrancy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'accentVibrancy');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByActiveLyricsFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activeLyricsFontWeightDelta');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByActiveLyricsIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activeLyricsIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByActiveLyricsIntensityDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activeLyricsIntensityDefaultMigrated');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAlbumSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'albumSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAlwaysBlurSheets() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'alwaysBlurSheets');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAmbientColorBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ambientColorBackground');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAnimateBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'animateBackgroundGradient');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAnimatePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'animatePlayerGradient');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByAppBlurStylePref({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'appBlurStylePref',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtistGroupByAlbum() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artistGroupByAlbum');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtistSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artistSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtworkVisualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artworkVisualizer');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtworkVisualizerColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artworkVisualizerColors');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtworkVisualizerIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artworkVisualizerIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByArtworkVisualizerSyncMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'artworkVisualizerSyncMs');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioBackCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioBackCacheSizeMB');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByAudioCacheSecs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioCacheSecs');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioCacheSizeMB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioCacheSizeMB');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByAudioFocus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioFocus');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioFocusReleaseOnPause() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioFocusReleaseOnPause');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioFocusRequestOnPlay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioFocusRequestOnPlay');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioFocusRestartOnGain() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioFocusRestartOnGain');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAudioFocusStopOnOtherSession() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioFocusStopOnOtherSession');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAutoLyricsFallback() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'autoLyricsFallback');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByAvatarDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avatarDynamicColor');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByBgBrightness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bgBrightness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByBgOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bgOpacity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByBlurMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'blurMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByBlurNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'blurNavbar');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByBlurredArtworkForLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'blurredArtworkForLyrics');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCardAccentBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardAccentBackground');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCardAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardAccentColors');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCardBlackBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardBlackBackground');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCollectionSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'collectionSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomBackgroundImagePath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'customBackgroundImagePath',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByCustomFontFamily({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'customFontFamily',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomFontFamilyLyrics({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'customFontFamilyLyrics',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomFontWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'customFontWeight');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomFontWeightDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'customFontWeightDelta');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomFontWeightLyrics({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'customFontWeightLyrics',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByCustomFontWeightLyricsDelta() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'customFontWeightLyricsDelta');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDarkTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'darkTheme');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDesktopBackgroundDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'desktopBackgroundDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDesktopSidebarNav() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'desktopSidebarNav');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDesktopUiScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'desktopUiScale');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDisableAnimatedDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'disableAnimatedDuration');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDisableBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'disableBlur');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDisableHaptics() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'disableHaptics');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDisableSquiggle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'disableSquiggle');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDownloadArtwork() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'downloadArtwork');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDynamicAccentColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dynamicAccentColor');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByDynamicColorActiveLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dynamicColorActiveLyrics');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDynamicLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dynamicLyrics');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEnableAudioCache() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enableAudioCache');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEnableDynamicTheming() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enableDynamicTheming');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByEnableInternet() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enableInternet');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEnableLyricsGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enableLyricsGradient');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEnablePlayerGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enablePlayerGradient');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEnableSlideGesture() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enableSlideGesture');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEqualizerEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'equalizerEnabled');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByEqualizerGlobalMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'equalizerGlobalMode');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByExclusiveHardwareMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exclusiveHardwareMode');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByFadePlayPauseStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fadePlayPauseStop');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByFirstTimeEqualizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'firstTimeEqualizer');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByForceHighRefreshRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'forceHighRefreshRate');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByFrostedMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'frostedMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByFrostedNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'frostedNavbar');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByFullAccentColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fullAccentColors');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByGenreSortOptionIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'genreSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByGlobalEqualizerGains() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'globalEqualizerGains');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByHapticStrength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hapticStrength');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByHeaderBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'headerBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByHomeDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'homeDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByHomeRedesignV1() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'homeRedesignV1');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByHomeSectionOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'homeSectionOrder');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByInactiveLyricsOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'inactiveLyricsOpacity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByIncludeSystemAndMessagingAudio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'includeSystemAndMessagingAudio');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByInfiniteTabSwipe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'infiniteTabSwipe');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByKeepBackgroundGradient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keepBackgroundGradient');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByKeepScreenAwake() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keepScreenAwake');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByKeepSongProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keepSongProgress');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLanguage({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'language', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLastPlayedSongId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPlayedSongId');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLastPositionMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPositionMs');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLastQueueIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastQueueIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLastQueueSongIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastQueueSongIds');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLetterSpacingPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'letterSpacingPercent');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLibraryDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'libraryDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLibraryFolders() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'libraryFolders');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLibraryPins() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'libraryPins');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLikeCelebrationAnimation() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'likeCelebrationAnimation');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsAlignment({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lyricsAlignment',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsFontScale() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsFontScale');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsGestureTutorialSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsGestureTutorialSeen');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsItalic() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsItalic');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsLineSpacing() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsLineSpacing');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsNoLineGrouping() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsNoLineGrouping');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsOffsetEarlierMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsOffsetEarlierMigrated');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsOffsetMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsOffsetMs');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsOffsetPerSongMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsOffsetPerSongMigrated');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsOwnBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsOwnBackground');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsProvider({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lyricsProvider',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsProviderOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsProviderOrder');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsProviderWordSyncMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsProviderWordSyncMigrated');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsProvidersOff() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsProvidersOff');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsStyle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsStyle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsSyncStyle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lyricsSyncStyle',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByLyricsTextCase({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lyricsTextCase',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByLyricsWeightOverride() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lyricsWeightOverride');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByM3StyledIcons() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'm3StyledIcons');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByMusicBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'musicBarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByMusicBarStylePref({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'musicBarStylePref',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByMusicDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'musicDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByNavTabOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'navTabOrder');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByNavbarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'navbarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByNavbarStylePref({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'navbarStylePref',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByNewNavbar() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'newNavbar');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPageHeaderBlurPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pageHeaderBlurPref');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByPauseOnDuck() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pauseOnDuck');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPermanentAudioFocusChange() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'permanentAudioFocusChange');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByPersistQueue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'persistQueue');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPillMusicBarPref() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pillMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayPauseStopFadeLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playPauseStopFadeLength');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerBlurStylePref({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'playerBlurStylePref',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerDynamicBackground() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerDynamicBackground');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerLyricLine() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerLyricLine');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerLyricLineTransition({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'playerLyricLineTransition',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByPlayerStyle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerStyle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerStyleAccent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerStyleAccent');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByPlayerStyleBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerStyleBlur');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressBarDesign() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressBarDesign');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressBarThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressBarThickness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressFreezeWhenPaused() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressFreezeWhenPaused');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressGrowThumbOnDrag() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressGrowThumbOnDrag');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressInactiveOpacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressInactiveOpacity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressThumbGap() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressThumbGap');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressThumbHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressThumbHeight');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressThumbStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressThumbStyle');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressThumbWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressThumbWidth');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressWaveFromStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressWaveFromStart');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressWaveHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressWaveHeight');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressWaveLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressWaveLength');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByProgressWaveSpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progressWaveSpeed');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeColors() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeColors');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeFields() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeFields');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeIcon() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeIcon');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeLayout() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeLayout');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeLook() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeLook');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeSeparator() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeSeparator');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByQualityBadgeShape() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityBadgeShape');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByRepeatMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'repeatMode');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByResumeAfterCall() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resumeAfterCall');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByResumeOnBluetoothConnect() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resumeOnBluetoothConnect');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByResumeOnStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resumeOnStart');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySaveDynamicColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saveDynamicColor');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySearchPlaysOnlySong() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'searchPlaysOnlySong');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySegmentedUtilityButtons() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'segmentedUtilityButtons');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySelectedAvatarAsset({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'selectedAvatarAsset',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctBySettingsV2() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'settingsV2');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctBySettingsV3() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'settingsV3');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySheetBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sheetBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowAlbumInQuickPicks() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showAlbumInQuickPicks');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowAlbumNextToArtist() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showAlbumNextToArtist');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowHeaderProfilePhoto() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHeaderProfilePhoto');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByShowHomeAlbums() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHomeAlbums');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowHomeArtists() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHomeArtists');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByShowHomeGenres() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHomeGenres');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowHomePlaylists() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHomePlaylists');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByShowHomeRecent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHomeRecent');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowLyricsRomanization() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showLyricsRomanization');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowLyricsTranslation() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showLyricsTranslation');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowPerformanceOptimizer() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showPerformanceOptimizer');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowQualityBadge() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showQualityBadge');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByShowRemainingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showRemainingTime');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByShuffle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'shuffle');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctBySongsDarkness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'songsDarkness');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctBySortAscending() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sortAscending');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySortStrategyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sortStrategyIndex');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByStackSansDefaultMigrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stackSansDefaultMigrated');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByStatusBarBlur() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'statusBarBlur');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByStatusBarBlurIntensity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'statusBarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByStopOnTaskRemoved() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stopOnTaskRemoved');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctBySwipeToSwitchTabs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'swipeToSwitchTabs');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByUseNewFont() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'useNewFont');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByUseNewFontLyrics() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'useNewFontLyrics');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByUserName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByUserPhotoPath({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'userPhotoPath',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByVolume() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'volume');
    });
  }
}

extension AppSettingsQueryProperty
    on QueryBuilder<AppSettings, AppSettings, QQueryProperty> {
  QueryBuilder<AppSettings, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> accentColorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'accentColor');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  accentVibrancyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'accentVibrancy');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  activeLyricsFontWeightDeltaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activeLyricsFontWeightDelta');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  activeLyricsIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activeLyricsIntensity');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  activeLyricsIntensityDefaultMigratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activeLyricsIntensityDefaultMigrated');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  albumSortOptionIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'albumSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> alwaysBlurSheetsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'alwaysBlurSheets');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  ambientColorBackgroundProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ambientColorBackground');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  animateBackgroundGradientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'animateBackgroundGradient');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  animatePlayerGradientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'animatePlayerGradient');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  appBlurStylePrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'appBlurStylePref');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  artistGroupByAlbumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artistGroupByAlbum');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  artistSortOptionIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artistSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  artworkVisualizerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artworkVisualizer');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  artworkVisualizerColorsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artworkVisualizerColors');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  artworkVisualizerIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artworkVisualizerIntensity');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  artworkVisualizerSyncMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'artworkVisualizerSyncMs');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  audioBackCacheSizeMBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioBackCacheSizeMB');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> audioCacheSecsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioCacheSecs');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> audioCacheSizeMBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioCacheSizeMB');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> audioFocusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioFocus');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  audioFocusReleaseOnPauseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioFocusReleaseOnPause');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  audioFocusRequestOnPlayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioFocusRequestOnPlay');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  audioFocusRestartOnGainProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioFocusRestartOnGain');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  audioFocusStopOnOtherSessionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioFocusStopOnOtherSession');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  autoLyricsFallbackProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'autoLyricsFallback');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  avatarDynamicColorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avatarDynamicColor');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> bgBrightnessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bgBrightness');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> bgOpacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bgOpacity');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  blurMusicBarPrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blurMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations> blurNavbarProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blurNavbar');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  blurredArtworkForLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blurredArtworkForLyrics');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  cardAccentBackgroundProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardAccentBackground');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> cardAccentColorsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardAccentColors');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  cardBlackBackgroundProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardBlackBackground');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  collectionSortOptionIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'collectionSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  customBackgroundImagePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customBackgroundImagePath');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  customFontFamilyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontFamily');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  customFontFamilyLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontFamilyLyrics');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> customFontWeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontWeight');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  customFontWeightDeltaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontWeightDelta');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  customFontWeightLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontWeightLyrics');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  customFontWeightLyricsDeltaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customFontWeightLyricsDelta');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> darkThemeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'darkTheme');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  desktopBackgroundDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'desktopBackgroundDarkness');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  desktopSidebarNavProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'desktopSidebarNav');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> desktopUiScaleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'desktopUiScale');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  disableAnimatedDurationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'disableAnimatedDuration');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> disableBlurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'disableBlur');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> disableHapticsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'disableHaptics');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> disableSquiggleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'disableSquiggle');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> downloadArtworkProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'downloadArtwork');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  dynamicAccentColorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dynamicAccentColor');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  dynamicColorActiveLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dynamicColorActiveLyrics');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> dynamicLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dynamicLyrics');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> enableAudioCacheProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enableAudioCache');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  enableDynamicThemingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enableDynamicTheming');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> enableInternetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enableInternet');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  enableLyricsGradientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enableLyricsGradient');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  enablePlayerGradientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enablePlayerGradient');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  enableSlideGestureProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enableSlideGesture');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> equalizerEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'equalizerEnabled');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  equalizerGlobalModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'equalizerGlobalMode');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  exclusiveHardwareModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exclusiveHardwareMode');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  fadePlayPauseStopProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fadePlayPauseStop');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  firstTimeEqualizerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'firstTimeEqualizer');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  forceHighRefreshRateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'forceHighRefreshRate');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  frostedMusicBarPrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'frostedMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> frostedNavbarProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'frostedNavbar');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  fullAccentColorsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fullAccentColors');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  genreSortOptionIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'genreSortOptionIndex');
    });
  }

  QueryBuilder<AppSettings, List<double>, QQueryOperations>
  globalEqualizerGainsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'globalEqualizerGains');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> hapticStrengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hapticStrength');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  headerBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'headerBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> homeDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'homeDarkness');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> homeRedesignV1Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'homeRedesignV1');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  homeSectionOrderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'homeSectionOrder');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  inactiveLyricsOpacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'inactiveLyricsOpacity');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  includeSystemAndMessagingAudioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'includeSystemAndMessagingAudio');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> infiniteTabSwipeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'infiniteTabSwipe');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  keepBackgroundGradientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keepBackgroundGradient');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations> keepScreenAwakeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keepScreenAwake');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> keepSongProgressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keepSongProgress');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> languageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'language');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations> lastPlayedSongIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPlayedSongId');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> lastPositionMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPositionMs');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> lastQueueIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastQueueIndex');
    });
  }

  QueryBuilder<AppSettings, List<int>, QQueryOperations>
  lastQueueSongIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastQueueSongIds');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  letterSpacingPercentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'letterSpacingPercent');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  libraryDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'libraryDarkness');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  libraryFoldersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'libraryFolders');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  libraryPinsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'libraryPins');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  likeCelebrationAnimationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'likeCelebrationAnimation');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  lyricsAlignmentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsAlignment');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  lyricsBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> lyricsDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsDarkness');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  lyricsFontScaleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsFontScale');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsGestureTutorialSeenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsGestureTutorialSeen');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> lyricsItalicProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsItalic');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  lyricsLineSpacingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsLineSpacing');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsNoLineGroupingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsNoLineGrouping');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsOffsetEarlierMigratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsOffsetEarlierMigrated');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> lyricsOffsetMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsOffsetMs');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsOffsetPerSongMigratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsOffsetPerSongMigrated');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsOwnBackgroundProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsOwnBackground');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> lyricsProviderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsProvider');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  lyricsProviderOrderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsProviderOrder');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  lyricsProviderWordSyncMigratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsProviderWordSyncMigrated');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  lyricsProvidersOffProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsProvidersOff');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> lyricsStyleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsStyle');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  lyricsSyncStyleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsSyncStyle');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> lyricsTextCaseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsTextCase');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  lyricsWeightOverrideProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lyricsWeightOverride');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> m3StyledIconsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'm3StyledIcons');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  musicBarBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'musicBarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  musicBarStylePrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'musicBarStylePref');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> musicDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'musicDarkness');
    });
  }

  QueryBuilder<AppSettings, List<String>, QQueryOperations>
  navTabOrderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navTabOrder');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  navbarBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navbarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  navbarStylePrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navbarStylePref');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> newNavbarProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'newNavbar');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  pageHeaderBlurPrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pageHeaderBlurPref');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> pauseOnDuckProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pauseOnDuck');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  permanentAudioFocusChangeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'permanentAudioFocusChange');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> persistQueueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'persistQueue');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  pillMusicBarPrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pillMusicBarPref');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations>
  playPauseStopFadeLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playPauseStopFadeLength');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  playerBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, String?, QQueryOperations>
  playerBlurStylePrefProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerBlurStylePref');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  playerDynamicBackgroundProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerDynamicBackground');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> playerLyricLineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerLyricLine');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  playerLyricLineTransitionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerLyricLineTransition');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> playerStyleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerStyle');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  playerStyleAccentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerStyleAccent');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> playerStyleBlurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerStyleBlur');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  progressBarDesignProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressBarDesign');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressBarThicknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressBarThickness');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  progressFreezeWhenPausedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressFreezeWhenPaused');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  progressGrowThumbOnDragProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressGrowThumbOnDrag');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressInactiveOpacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressInactiveOpacity');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressThumbGapProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressThumbGap');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressThumbHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressThumbHeight');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  progressThumbStyleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressThumbStyle');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressThumbWidthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressThumbWidth');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  progressWaveFromStartProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressWaveFromStart');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressWaveHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressWaveHeight');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressWaveLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressWaveLength');
    });
  }

  QueryBuilder<AppSettings, double?, QQueryOperations>
  progressWaveSpeedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progressWaveSpeed');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  qualityBadgeColorsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeColors');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  qualityBadgeFieldsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeFields');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations> qualityBadgeIconProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeIcon');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  qualityBadgeLayoutProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeLayout');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations> qualityBadgeLookProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeLook');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  qualityBadgeSeparatorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeSeparator');
    });
  }

  QueryBuilder<AppSettings, int?, QQueryOperations>
  qualityBadgeShapeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityBadgeShape');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> repeatModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'repeatMode');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> resumeAfterCallProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resumeAfterCall');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  resumeOnBluetoothConnectProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resumeOnBluetoothConnect');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> resumeOnStartProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resumeOnStart');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> saveDynamicColorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saveDynamicColor');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  searchPlaysOnlySongProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'searchPlaysOnlySong');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  segmentedUtilityButtonsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'segmentedUtilityButtons');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations>
  selectedAvatarAssetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'selectedAvatarAsset');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> settingsV2Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'settingsV2');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> settingsV3Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'settingsV3');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  sheetBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sheetBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showAlbumInQuickPicksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showAlbumInQuickPicks');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showAlbumNextToArtistProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showAlbumNextToArtist');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showHeaderProfilePhotoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHeaderProfilePhoto');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> showHomeAlbumsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHomeAlbums');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> showHomeArtistsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHomeArtists');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> showHomeGenresProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHomeGenres');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  showHomePlaylistsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHomePlaylists');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> showHomeRecentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHomeRecent');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showLyricsRomanizationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showLyricsRomanization');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showLyricsTranslationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showLyricsTranslation');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  showPerformanceOptimizerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showPerformanceOptimizer');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> showQualityBadgeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showQualityBadge');
    });
  }

  QueryBuilder<AppSettings, bool?, QQueryOperations>
  showRemainingTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showRemainingTime');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> shuffleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'shuffle');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> songsDarknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'songsDarkness');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> sortAscendingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sortAscending');
    });
  }

  QueryBuilder<AppSettings, int, QQueryOperations> sortStrategyIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sortStrategyIndex');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  stackSansDefaultMigratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stackSansDefaultMigrated');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> statusBarBlurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'statusBarBlur');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations>
  statusBarBlurIntensityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'statusBarBlurIntensity');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  stopOnTaskRemovedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stopOnTaskRemoved');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations>
  swipeToSwitchTabsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'swipeToSwitchTabs');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> useNewFontProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'useNewFont');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> useNewFontLyricsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'useNewFontLyrics');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> userNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userName');
    });
  }

  QueryBuilder<AppSettings, String, QQueryOperations> userPhotoPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userPhotoPath');
    });
  }

  QueryBuilder<AppSettings, double, QQueryOperations> volumeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'volume');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetTrustedDeviceCollection on Isar {
  IsarCollection<TrustedDevice> get trustedDevices => this.collection();
}

const TrustedDeviceSchema = CollectionSchema(
  name: r'TrustedDevice',
  id: -5886672128197132756,
  properties: {
    r'deviceId': PropertySchema(
      id: 0,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'deviceName': PropertySchema(
      id: 1,
      name: r'deviceName',
      type: IsarType.string,
    ),
    r'lastSeenAt': PropertySchema(
      id: 2,
      name: r'lastSeenAt',
      type: IsarType.dateTime,
    ),
    r'pairedAt': PropertySchema(
      id: 3,
      name: r'pairedAt',
      type: IsarType.dateTime,
    ),
    r'platform': PropertySchema(
      id: 4,
      name: r'platform',
      type: IsarType.string,
    ),
    r'publicKeyBase64': PropertySchema(
      id: 5,
      name: r'publicKeyBase64',
      type: IsarType.string,
    ),
    r'sharedSecretBase64': PropertySchema(
      id: 6,
      name: r'sharedSecretBase64',
      type: IsarType.string,
    ),
  },

  estimateSize: _trustedDeviceEstimateSize,
  serialize: _trustedDeviceSerialize,
  deserialize: _trustedDeviceDeserialize,
  deserializeProp: _trustedDeviceDeserializeProp,
  idName: r'id',
  indexes: {
    r'deviceId': IndexSchema(
      id: 4442814072367132509,
      name: r'deviceId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _trustedDeviceGetId,
  getLinks: _trustedDeviceGetLinks,
  attach: _trustedDeviceAttach,
  version: '3.4.1',
);

int _trustedDeviceEstimateSize(
  TrustedDevice object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deviceId.length * 3;
  bytesCount += 3 + object.deviceName.length * 3;
  bytesCount += 3 + object.platform.length * 3;
  bytesCount += 3 + object.publicKeyBase64.length * 3;
  bytesCount += 3 + object.sharedSecretBase64.length * 3;
  return bytesCount;
}

void _trustedDeviceSerialize(
  TrustedDevice object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.deviceId);
  writer.writeString(offsets[1], object.deviceName);
  writer.writeDateTime(offsets[2], object.lastSeenAt);
  writer.writeDateTime(offsets[3], object.pairedAt);
  writer.writeString(offsets[4], object.platform);
  writer.writeString(offsets[5], object.publicKeyBase64);
  writer.writeString(offsets[6], object.sharedSecretBase64);
}

TrustedDevice _trustedDeviceDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TrustedDevice();
  object.deviceId = reader.readString(offsets[0]);
  object.deviceName = reader.readString(offsets[1]);
  object.id = id;
  object.lastSeenAt = reader.readDateTime(offsets[2]);
  object.pairedAt = reader.readDateTime(offsets[3]);
  object.platform = reader.readString(offsets[4]);
  object.publicKeyBase64 = reader.readString(offsets[5]);
  object.sharedSecretBase64 = reader.readString(offsets[6]);
  return object;
}

P _trustedDeviceDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _trustedDeviceGetId(TrustedDevice object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _trustedDeviceGetLinks(TrustedDevice object) {
  return [];
}

void _trustedDeviceAttach(
  IsarCollection<dynamic> col,
  Id id,
  TrustedDevice object,
) {
  object.id = id;
}

extension TrustedDeviceByIndex on IsarCollection<TrustedDevice> {
  Future<TrustedDevice?> getByDeviceId(String deviceId) {
    return getByIndex(r'deviceId', [deviceId]);
  }

  TrustedDevice? getByDeviceIdSync(String deviceId) {
    return getByIndexSync(r'deviceId', [deviceId]);
  }

  Future<bool> deleteByDeviceId(String deviceId) {
    return deleteByIndex(r'deviceId', [deviceId]);
  }

  bool deleteByDeviceIdSync(String deviceId) {
    return deleteByIndexSync(r'deviceId', [deviceId]);
  }

  Future<List<TrustedDevice?>> getAllByDeviceId(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'deviceId', values);
  }

  List<TrustedDevice?> getAllByDeviceIdSync(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'deviceId', values);
  }

  Future<int> deleteAllByDeviceId(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'deviceId', values);
  }

  int deleteAllByDeviceIdSync(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'deviceId', values);
  }

  Future<Id> putByDeviceId(TrustedDevice object) {
    return putByIndex(r'deviceId', object);
  }

  Id putByDeviceIdSync(TrustedDevice object, {bool saveLinks = true}) {
    return putByIndexSync(r'deviceId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDeviceId(List<TrustedDevice> objects) {
    return putAllByIndex(r'deviceId', objects);
  }

  List<Id> putAllByDeviceIdSync(
    List<TrustedDevice> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'deviceId', objects, saveLinks: saveLinks);
  }
}

extension TrustedDeviceQueryWhereSort
    on QueryBuilder<TrustedDevice, TrustedDevice, QWhere> {
  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension TrustedDeviceQueryWhere
    on QueryBuilder<TrustedDevice, TrustedDevice, QWhereClause> {
  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause> deviceIdEqualTo(
    String deviceId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'deviceId', value: [deviceId]),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterWhereClause>
  deviceIdNotEqualTo(String deviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId',
                lower: [deviceId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'deviceId',
                lower: [],
                upper: [deviceId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension TrustedDeviceQueryFilter
    on QueryBuilder<TrustedDevice, TrustedDevice, QFilterCondition> {
  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'deviceId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'deviceId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'deviceId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'deviceId', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'deviceName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'deviceName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'deviceName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'deviceName', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  deviceNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'deviceName', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  lastSeenAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastSeenAt', value: value),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  lastSeenAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastSeenAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  lastSeenAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastSeenAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  lastSeenAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastSeenAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  pairedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pairedAt', value: value),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  pairedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pairedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  pairedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pairedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  pairedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pairedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'platform',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'platform',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'platform',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'platform', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  platformIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'platform', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64EqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'publicKeyBase64',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64StartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64EndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64Contains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'publicKeyBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64Matches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'publicKeyBase64',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'publicKeyBase64', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  publicKeyBase64IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'publicKeyBase64', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64EqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sharedSecretBase64',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64StartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64EndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64Contains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'sharedSecretBase64',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64Matches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'sharedSecretBase64',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sharedSecretBase64', value: ''),
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterFilterCondition>
  sharedSecretBase64IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'sharedSecretBase64', value: ''),
      );
    });
  }
}

extension TrustedDeviceQueryObject
    on QueryBuilder<TrustedDevice, TrustedDevice, QFilterCondition> {}

extension TrustedDeviceQueryLinks
    on QueryBuilder<TrustedDevice, TrustedDevice, QFilterCondition> {}

extension TrustedDeviceQuerySortBy
    on QueryBuilder<TrustedDevice, TrustedDevice, QSortBy> {
  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> sortByDeviceName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByDeviceNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> sortByLastSeenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeenAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByLastSeenAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeenAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> sortByPairedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pairedAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByPairedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pairedAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> sortByPlatform() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'platform', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByPlatformDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'platform', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByPublicKeyBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'publicKeyBase64', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortByPublicKeyBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'publicKeyBase64', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortBySharedSecretBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sharedSecretBase64', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  sortBySharedSecretBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sharedSecretBase64', Sort.desc);
    });
  }
}

extension TrustedDeviceQuerySortThenBy
    on QueryBuilder<TrustedDevice, TrustedDevice, QSortThenBy> {
  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByDeviceName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByDeviceNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByLastSeenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeenAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByLastSeenAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeenAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByPairedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pairedAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByPairedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pairedAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy> thenByPlatform() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'platform', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByPlatformDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'platform', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByPublicKeyBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'publicKeyBase64', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenByPublicKeyBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'publicKeyBase64', Sort.desc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenBySharedSecretBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sharedSecretBase64', Sort.asc);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QAfterSortBy>
  thenBySharedSecretBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sharedSecretBase64', Sort.desc);
    });
  }
}

extension TrustedDeviceQueryWhereDistinct
    on QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> {
  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> distinctByDeviceId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> distinctByDeviceName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> distinctByLastSeenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSeenAt');
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> distinctByPairedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pairedAt');
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct> distinctByPlatform({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'platform', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct>
  distinctByPublicKeyBase64({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'publicKeyBase64',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<TrustedDevice, TrustedDevice, QDistinct>
  distinctBySharedSecretBase64({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'sharedSecretBase64',
        caseSensitive: caseSensitive,
      );
    });
  }
}

extension TrustedDeviceQueryProperty
    on QueryBuilder<TrustedDevice, TrustedDevice, QQueryProperty> {
  QueryBuilder<TrustedDevice, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TrustedDevice, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<TrustedDevice, String, QQueryOperations> deviceNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceName');
    });
  }

  QueryBuilder<TrustedDevice, DateTime, QQueryOperations> lastSeenAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSeenAt');
    });
  }

  QueryBuilder<TrustedDevice, DateTime, QQueryOperations> pairedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pairedAt');
    });
  }

  QueryBuilder<TrustedDevice, String, QQueryOperations> platformProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'platform');
    });
  }

  QueryBuilder<TrustedDevice, String, QQueryOperations>
  publicKeyBase64Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'publicKeyBase64');
    });
  }

  QueryBuilder<TrustedDevice, String, QQueryOperations>
  sharedSecretBase64Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sharedSecretBase64');
    });
  }
}
