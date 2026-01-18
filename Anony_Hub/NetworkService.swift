//
//  NetworkService.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 19/10/2568 BE.
//

import Foundation
import Alamofire

struct Todo: Decodable { let id: Int; let title: String; let completed: Bool }

enum NetworkService {
    static func fetchSampleTodo(completion: @escaping (Result<Todo, Error>) -> Void) {
        AF.request("https://jsonplaceholder.typicode.com/todos/1")
            .validate()
            .responseDecodable(of: Todo.self) { resp in
                switch resp.result {
                case .success(let todo): completion(.success(todo))
                case .failure(let err): completion(.failure(err))
                }
            }
    }
}
