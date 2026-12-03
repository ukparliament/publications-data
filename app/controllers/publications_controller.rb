class PublicationsController < AuthenticatedController
  include Pagy::Method
  include ApplicationHelper # For nice date time

  MAIN_PAGE_TITLE = 'Publications'
  DEFAULT_PAGE_SIZE = 25

  def index
    get_publications = Datagraphs::Api::GetPublications.new
    @total_count = get_publications.get_total

    @pagy, _ = pagy(:offset, [], count: @total_count, page: params[:page], limit: DEFAULT_PAGE_SIZE)

    @publications = get_publications.all(skip: @pagy.offset, limit: @pagy.limit)

    @rss_url = publications_url

    respond_to do |format|
      format.html
      format.rss do
        @rss_description = "Latest research briefings"
        render 'publications/publications'
      end
    end

    @crumb << { label: MAIN_PAGE_TITLE, url: publications_path }
    @crumb << { label: 'Published', url: nil }

    @page_title = MAIN_PAGE_TITLE
  end

  def unpublished
    @total_count = Datagraphs::Api::GetUnpublishedPublications.new.get_total

    @pagy, _ = pagy(:offset, [], count: @total_count, page: params[:page], limit: 25)

    @publications = Datagraphs::Api::GetUnpublishedPublications.new.all(
      skip: @pagy.offset,
      limit: @pagy.limit
    )

    @page_title = MAIN_PAGE_TITLE

    @crumb << { label: MAIN_PAGE_TITLE, url: publications_path }
    @crumb << { label: 'Unpublished', url: nil }
  end

  def withdrawn
    get_withdrawn_publications = Datagraphs::Api::GetWithdrawnPublications.new
    @total_count = get_withdrawn_publications.total

    @pagy, _ = pagy(:offset, [], count: @total_count, page: params[:page], limit: 25)

    @publications = get_withdrawn_publications.all(
      skip: @pagy.offset,
      limit: @pagy.limit
    )

    @page_title = MAIN_PAGE_TITLE

    @crumb << { label: MAIN_PAGE_TITLE, url: publications_path }
    @crumb << { label: 'Withdrawn', url: nil }
  end

  def show
    @publication_work_id = params[:id]
    get_publication = Datagraphs::Api::GetPublication.new

    @publication = get_publication.and_published_publication_details(publication_work_id: @publication_work_id)

    sort_out_publication_details(get_publication)

    title = @publication.title || @expression_titles.first.expression_title

    @crumb << { label: MAIN_PAGE_TITLE, url: publications_path }
    @crumb << { label: title, url: nil }
    @page_title =  title
  end

  private

  def sort_out_publication_details(get_publication = Datagraphs::Api::GetPublication.new)
    published_expression_id = @publication.published_expression_id

    if published_expression_id.blank?
      @expression_titles = Datagraphs::Api::GetExpressions.new.for(publication_work_id: @publication_work_id)
    else
      expression_details = Datagraphs::Api::GetExpressionDetails.new.for(publication_expression_id: published_expression_id)

      @teaser_text = expression_details.teaser_text
      @summary = expression_details.summary
      @summary_word_count = ActionView::Base.full_sanitizer.sanitize(@summary).split(/\s+/).count
      @summary_reading_time = [(@summary_word_count / 200.0).ceil, 1].max
    end

    @optional_extras = get_publication.and_optional_extras(publication_work_id: @publication_work_id)
    @related_works = get_publication.and_related_works(publication_work_id: @publication_work_id)
    @related_links = get_publication.and_related_links(publication_work_id: @publication_work_id)
    @merged_and_split_details = get_publication.and_merged_and_split_details(publication_work_id: @publication_work_id)

    # We do this differently as we need to merge the dates in there
    @disclaimers = @optional_extras.disclaimers

    @withdrawal_periods = @optional_extras.withdrawal_periods

    @contributions = get_publication.and_contributors(publication_work_id: @publication_work_id)

    resources = get_publication.and_resources(publication_work_id: @publication_work_id)
    @grouped_resources = resources.select { |resource| resource.file_title.present? }.group_by(&:resource_type)
  end
end
