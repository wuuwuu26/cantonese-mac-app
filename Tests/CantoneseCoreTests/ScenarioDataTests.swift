import Testing
@testable import CantoneseCore

@Suite struct ScenarioDataTests {
    @Test func hasSixScenarios() {
        let scenarios = ContentLoader.loadScenarios()
        #expect(scenarios.count == 6)
    }

    @Test func hasAtLeastFortyLines() {
        let scenarios = ContentLoader.loadScenarios()
        let totalLines = scenarios.flatMap { $0.lines }.count
        #expect(totalLines >= 40)
    }

    @Test func eachScenarioHasSixToEightLines() {
        let scenarios = ContentLoader.loadScenarios()
        for scenario in scenarios {
            #expect((6...8).contains(scenario.lines.count),
                    "scenario \(scenario.id) has \(scenario.lines.count) lines")
        }
    }

    @Test func everyLineHasTextAndJyutping() {
        let scenarios = ContentLoader.loadScenarios()
        for scenario in scenarios {
            for line in scenario.lines {
                #expect(!line.text.isEmpty, "\(line.id) has empty text")
                #expect(!line.jyutping.isEmpty, "\(line.id) has empty jyutping")
            }
        }
    }

    @Test func allLineIdsAreUnique() {
        let scenarios = ContentLoader.loadScenarios()
        let ids = scenarios.flatMap { $0.lines }.map { $0.id }
        #expect(Set(ids).count == ids.count)
    }
}
