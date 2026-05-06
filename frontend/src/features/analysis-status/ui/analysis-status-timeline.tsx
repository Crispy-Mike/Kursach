import { pipelineStatuses } from '../model/pipeline-statuses'

interface AnalysisStatusTimelineProps {
  statuses: string[]
}

export const AnalysisStatusTimeline = ({ statuses }: AnalysisStatusTimelineProps) => {
  if (!statuses || statuses.length === 0) {
    return null
  }

  return (
    <div className="status-timeline" aria-label="Хронология статуса анализа">
      {statuses.map((status, index) => (
        <div key={index} className="status-timeline__item">
          <span>{status}</span>
        </div>
      ))}
    </div>
  )
}
