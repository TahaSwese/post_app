typedef RepositoryMap = Map<String, dynamic>;
typedef FromMap<T> = T Function(RepositoryMap json);
typedef ToMap<T> = RepositoryMap Function(T data);
typedef FromJson<T> = T Function(String json);
typedef ToJson<T> = String Function(T data);