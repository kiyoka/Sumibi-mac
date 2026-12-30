import XCTest
@testable import SumibiCore

final class ModelPresetTests: XCTestCase {
    func testDefaultModelIsGPT6Sol() {
        XCTAssertEqual(ProviderConfiguration.defaultModel, "gpt-6-sol")
        XCTAssertEqual(ProviderConfiguration().model, "gpt-6-sol")
    }

    func testPresetsAreListedWithTheDefaultFirst() {
        XCTAssertEqual(ModelPreset.allCases.map(\.model), ["gpt-6-sol", "gpt-6-luna", "gpt-5.6-terra"])
    }

    func testPresetIsFoundOnlyForItsExactModelName() {
        XCTAssertEqual(ModelPreset(model: "gpt-6-luna"), .gpt6Luna)
        XCTAssertEqual(ModelPreset(model: " gpt-6-sol "), .gpt6Sol)
        XCTAssertNil(ModelPreset(model: "gpt-6-sol-2026-09-01"))
        XCTAssertNil(ModelPreset(model: "llama3"))
    }

    func testLegacyDefaultIsMigratedOnlyOnce() {
        let legacy = ProviderConfiguration(endpoint: "https://example.com", model: "gpt-5.6-terra")
        XCTAssertEqual(legacy.migratingLegacyDefaultModel(alreadyMigrated: false),
                       ProviderConfiguration(endpoint: "https://example.com", model: "gpt-6-sol"))
        XCTAssertEqual(legacy.migratingLegacyDefaultModel(alreadyMigrated: true), legacy)
    }

    func testOtherModelsAreNotMigrated() {
        for model in ["gpt-6-luna", "gpt-6-sol", "my-local-model"] {
            let configuration = ProviderConfiguration(model: model)
            XCTAssertEqual(configuration.migratingLegacyDefaultModel(alreadyMigrated: false), configuration)
        }
    }

    func testRequestBodyCarriesPresetSettings() throws {
        XCTAssertEqual(try body(model: "gpt-6-sol")["reasoning_effort"] as? String, "none")
        XCTAssertEqual(try body(model: "gpt-6-sol")["verbosity"] as? String, "low")
        XCTAssertEqual(try body(model: "gpt-6-luna")["verbosity"] as? String, "low")
        XCTAssertEqual(try body(model: "gpt-5.6-terra")["reasoning_effort"] as? String, "none")
        XCTAssertNil(try body(model: "gpt-5.6-terra")["verbosity"])
    }

    func testRequestBodyForCustomModelHasNoPresetSettings() throws {
        let json = try body(model: "my-local-model")
        XCTAssertEqual(json["model"] as? String, "my-local-model")
        XCTAssertNil(json["reasoning_effort"])
        XCTAssertNil(json["verbosity"])
    }

    func testGeminiModelOptionsAndDefaultGoogleModel() {
        XCTAssertEqual(ProviderConfiguration.defaultGoogleModel, "gemini-3.6-flash")
        XCTAssertEqual(GeminiModelOption.allCases.map(\.rawValue), ["gemini-3.6-flash", "gemini-3.5-flash-lite"])
        XCTAssertEqual(GeminiModelOption.quality.reasoningEffort, "minimal")
        XCTAssertEqual(GeminiModelOption.quality.temperature, 1)
        XCTAssertEqual(GeminiModelOption.economy.reasoningEffort, "minimal")
        XCTAssertNil(GeminiModelOption.economy.temperature)
    }

    func testGoogleProviderIsNotChangedByLegacyDefaultModelMigration() {
        let google = ProviderConfiguration(
            provider: .google,
            endpoint: AIProvider.google.defaultEndpoint,
            model: GeminiModelOption.economy.rawValue
        )
        XCTAssertEqual(google.migratingLegacyDefaultModel(alreadyMigrated: false), google)
    }

    func testGeminiRequestBodyIncludesGeminiOptionsWithoutOpenAIVerbosity() throws {
        let googleEndpoint = URL(string: AIProvider.google.defaultEndpoint)!
        let quality = try body(model: "gemini-3.6-flash", endpoint: googleEndpoint)
        XCTAssertEqual(quality["model"] as? String, "gemini-3.6-flash")
        XCTAssertEqual(quality["reasoning_effort"] as? String, "minimal")
        XCTAssertEqual(quality["temperature"] as? Double, 1)
        XCTAssertNil(quality["verbosity"])

        let economy = try body(model: "gemini-3.5-flash-lite", endpoint: googleEndpoint)
        XCTAssertEqual(economy["model"] as? String, "gemini-3.5-flash-lite")
        XCTAssertEqual(economy["reasoning_effort"] as? String, "minimal")
        XCTAssertNil(economy["temperature"])
        XCTAssertNil(economy["verbosity"])
    }

    func testCustomEndpointDoesNotInjectOpenAIOrGeminiSpecificParameters() throws {
        let customEndpoint = URL(string: "https://custom.example.com/v1")!
        for model in ["gpt-6-sol", "gpt-6-luna", "gemini-3.6-flash", "gemini-3.5-flash-lite"] {
            let json = try body(model: model, endpoint: customEndpoint)
            XCTAssertEqual(json["model"] as? String, model)
            XCTAssertNil(json["reasoning_effort"])
            XCTAssertNil(json["verbosity"])
            XCTAssertNil(json["temperature"])
            XCTAssertNil(json["max_tokens"])
            XCTAssertNil(json["frequency_penalty"])
        }
    }

    func testLocalEndpointsSetSafeTokenLimitsAndAlternativesFrequencyPenalty() throws {
        for rawEndpoint in ["http://localhost:1234/v1", "http://127.0.0.1:1234/v1", "http://[::1]:1234/v1"] {
            let endpoint = try XCTUnwrap(URL(string: rawEndpoint))
            let first = try body(model: "sumibi-gemma4-6bit-64e", endpoint: endpoint,
                                 request: ConversionRequest(source: "jituunnyou", mode: .first))
            XCTAssertEqual(first["max_tokens"] as? Int, 256)
            XCTAssertNil(first["frequency_penalty"])
            XCTAssertNil(first["reasoning_effort"])

            let longFirst = try body(model: "sumibi-gemma4-6bit-64e", endpoint: endpoint,
                                     request: ConversionRequest(source: String(repeating: "a", count: 200), mode: .first))
            XCTAssertEqual(longFirst["max_tokens"] as? Int, 528)

            let alternatives = try body(model: "sumibi-gemma4-6bit-64e", endpoint: endpoint,
                                        request: ConversionRequest(source: "jituunnyou", mode: .alternatives))
            XCTAssertEqual(alternatives["max_tokens"] as? Int, 512)
            XCTAssertEqual(alternatives["frequency_penalty"] as? Double, 0.3)
        }
    }

    private func body(
        model: String,
        endpoint: URL = URL(string: ProviderConfiguration.defaultEndpoint)!,
        request: ConversionRequest = ConversionRequest(source: "ohayou")
    ) throws -> [String: Any] {
        let data = try OpenAICompatibleClient.requestBody(
            for: request,
            model: model,
            endpoint: endpoint
        )
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }
}
