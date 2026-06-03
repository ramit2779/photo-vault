// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPhotoModelCollection on Isar {
  IsarCollection<PhotoModel> get photoModels => this.collection();
}

const PhotoModelSchema = CollectionSchema(
  name: r'PhotoModel',
  id: -2122015663171639146,
  properties: {
    r'addedAtMs': PropertySchema(
      id: 0,
      name: r'addedAtMs',
      type: IsarType.long,
    ),
    r'albumName': PropertySchema(
      id: 1,
      name: r'albumName',
      type: IsarType.string,
    ),
    r'encryptedPath': PropertySchema(
      id: 2,
      name: r'encryptedPath',
      type: IsarType.string,
    ),
    r'encryptedThumbnailPath': PropertySchema(
      id: 3,
      name: r'encryptedThumbnailPath',
      type: IsarType.string,
    ),
    r'fileSize': PropertySchema(
      id: 4,
      name: r'fileSize',
      type: IsarType.long,
    ),
    r'nonce': PropertySchema(
      id: 5,
      name: r'nonce',
      type: IsarType.string,
    ),
    r'vaultType': PropertySchema(
      id: 6,
      name: r'vaultType',
      type: IsarType.long,
    )
  },
  estimateSize: _photoModelEstimateSize,
  serialize: _photoModelSerialize,
  deserialize: _photoModelDeserialize,
  deserializeProp: _photoModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'encryptedPath': IndexSchema(
      id: 2527448905809460350,
      name: r'encryptedPath',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'encryptedPath',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'vaultType': IndexSchema(
      id: -1463147517534154076,
      name: r'vaultType',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'vaultType',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _photoModelGetId,
  getLinks: _photoModelGetLinks,
  attach: _photoModelAttach,
  version: '3.1.0+1',
);

int _photoModelEstimateSize(
  PhotoModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.albumName.length * 3;
  bytesCount += 3 + object.encryptedPath.length * 3;
  bytesCount += 3 + object.encryptedThumbnailPath.length * 3;
  bytesCount += 3 + object.nonce.length * 3;
  return bytesCount;
}

void _photoModelSerialize(
  PhotoModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.addedAtMs);
  writer.writeString(offsets[1], object.albumName);
  writer.writeString(offsets[2], object.encryptedPath);
  writer.writeString(offsets[3], object.encryptedThumbnailPath);
  writer.writeLong(offsets[4], object.fileSize);
  writer.writeString(offsets[5], object.nonce);
  writer.writeLong(offsets[6], object.vaultType);
}

PhotoModel _photoModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PhotoModel();
  object.addedAtMs = reader.readLong(offsets[0]);
  object.albumName = reader.readString(offsets[1]);
  object.encryptedPath = reader.readString(offsets[2]);
  object.encryptedThumbnailPath = reader.readString(offsets[3]);
  object.fileSize = reader.readLong(offsets[4]);
  object.id = id;
  object.nonce = reader.readString(offsets[5]);
  object.vaultType = reader.readLong(offsets[6]);
  return object;
}

P _photoModelDeserializeProp<P>(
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
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _photoModelGetId(PhotoModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _photoModelGetLinks(PhotoModel object) {
  return [];
}

void _photoModelAttach(IsarCollection<dynamic> col, Id id, PhotoModel object) {
  object.id = id;
}

extension PhotoModelQueryWhereSort
    on QueryBuilder<PhotoModel, PhotoModel, QWhere> {
  QueryBuilder<PhotoModel, PhotoModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhere> anyVaultType() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'vaultType'),
      );
    });
  }
}

extension PhotoModelQueryWhere
    on QueryBuilder<PhotoModel, PhotoModel, QWhereClause> {
  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> encryptedPathEqualTo(
      String encryptedPath) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'encryptedPath',
        value: [encryptedPath],
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause>
      encryptedPathNotEqualTo(String encryptedPath) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encryptedPath',
              lower: [],
              upper: [encryptedPath],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encryptedPath',
              lower: [encryptedPath],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encryptedPath',
              lower: [encryptedPath],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encryptedPath',
              lower: [],
              upper: [encryptedPath],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> vaultTypeEqualTo(
      int vaultType) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'vaultType',
        value: [vaultType],
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> vaultTypeNotEqualTo(
      int vaultType) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vaultType',
              lower: [],
              upper: [vaultType],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vaultType',
              lower: [vaultType],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vaultType',
              lower: [vaultType],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vaultType',
              lower: [],
              upper: [vaultType],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> vaultTypeGreaterThan(
    int vaultType, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vaultType',
        lower: [vaultType],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> vaultTypeLessThan(
    int vaultType, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vaultType',
        lower: [],
        upper: [vaultType],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterWhereClause> vaultTypeBetween(
    int lowerVaultType,
    int upperVaultType, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vaultType',
        lower: [lowerVaultType],
        includeLower: includeLower,
        upper: [upperVaultType],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PhotoModelQueryFilter
    on QueryBuilder<PhotoModel, PhotoModel, QFilterCondition> {
  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> addedAtMsEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'addedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      addedAtMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'addedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> addedAtMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'addedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> addedAtMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'addedAtMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      albumNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'albumName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      albumNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'albumName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> albumNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'albumName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      albumNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'albumName',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      albumNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'albumName',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'encryptedPath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'encryptedPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'encryptedPath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encryptedPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'encryptedPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'encryptedThumbnailPath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'encryptedThumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'encryptedThumbnailPath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encryptedThumbnailPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      encryptedThumbnailPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'encryptedThumbnailPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> fileSizeEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileSize',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      fileSizeGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fileSize',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> fileSizeLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fileSize',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> fileSizeBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fileSize',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nonce',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nonce',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nonce',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> nonceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nonce',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      nonceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nonce',
        value: '',
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> vaultTypeEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vaultType',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition>
      vaultTypeGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'vaultType',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> vaultTypeLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'vaultType',
        value: value,
      ));
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterFilterCondition> vaultTypeBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'vaultType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PhotoModelQueryObject
    on QueryBuilder<PhotoModel, PhotoModel, QFilterCondition> {}

extension PhotoModelQueryLinks
    on QueryBuilder<PhotoModel, PhotoModel, QFilterCondition> {}

extension PhotoModelQuerySortBy
    on QueryBuilder<PhotoModel, PhotoModel, QSortBy> {
  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByAddedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAtMs', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByAddedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAtMs', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByAlbumName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumName', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByAlbumNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumName', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByEncryptedPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPath', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByEncryptedPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPath', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy>
      sortByEncryptedThumbnailPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedThumbnailPath', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy>
      sortByEncryptedThumbnailPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedThumbnailPath', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByFileSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileSize', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByFileSizeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileSize', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByNonce() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nonce', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByNonceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nonce', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByVaultType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vaultType', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> sortByVaultTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vaultType', Sort.desc);
    });
  }
}

extension PhotoModelQuerySortThenBy
    on QueryBuilder<PhotoModel, PhotoModel, QSortThenBy> {
  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByAddedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAtMs', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByAddedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAtMs', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByAlbumName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumName', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByAlbumNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'albumName', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByEncryptedPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPath', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByEncryptedPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPath', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy>
      thenByEncryptedThumbnailPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedThumbnailPath', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy>
      thenByEncryptedThumbnailPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedThumbnailPath', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByFileSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileSize', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByFileSizeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileSize', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByNonce() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nonce', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByNonceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nonce', Sort.desc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByVaultType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vaultType', Sort.asc);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QAfterSortBy> thenByVaultTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vaultType', Sort.desc);
    });
  }
}

extension PhotoModelQueryWhereDistinct
    on QueryBuilder<PhotoModel, PhotoModel, QDistinct> {
  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByAddedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'addedAtMs');
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByAlbumName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'albumName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByEncryptedPath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encryptedPath',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct>
      distinctByEncryptedThumbnailPath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encryptedThumbnailPath',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByFileSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fileSize');
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByNonce(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nonce', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PhotoModel, PhotoModel, QDistinct> distinctByVaultType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vaultType');
    });
  }
}

extension PhotoModelQueryProperty
    on QueryBuilder<PhotoModel, PhotoModel, QQueryProperty> {
  QueryBuilder<PhotoModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PhotoModel, int, QQueryOperations> addedAtMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'addedAtMs');
    });
  }

  QueryBuilder<PhotoModel, String, QQueryOperations> albumNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'albumName');
    });
  }

  QueryBuilder<PhotoModel, String, QQueryOperations> encryptedPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encryptedPath');
    });
  }

  QueryBuilder<PhotoModel, String, QQueryOperations>
      encryptedThumbnailPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encryptedThumbnailPath');
    });
  }

  QueryBuilder<PhotoModel, int, QQueryOperations> fileSizeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fileSize');
    });
  }

  QueryBuilder<PhotoModel, String, QQueryOperations> nonceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nonce');
    });
  }

  QueryBuilder<PhotoModel, int, QQueryOperations> vaultTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vaultType');
    });
  }
}
