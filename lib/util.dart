String fileUrl({
  required String collectionId,
  required String recordId,
  required String fileName,
}) {
  return 'http://127.0.0.1:8090/api/files/$collectionId/$recordId/$fileName';
}
