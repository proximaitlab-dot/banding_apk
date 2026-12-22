// 1. Server Exception (API Issues)
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    required this.message, 
    this.statusCode
  });
}

// 2. Cache Exception (Local Database Issues - helpful for later)
class CacheException implements Exception {
  final String message;

  const CacheException({this.message = 'Cache Error'});
}