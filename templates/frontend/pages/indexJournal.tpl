{**
 * templates/frontend/pages/indexJournal.tpl
 *
 * Journal Pulse theme. Home page of a journal, built from full-width bands:
 * hero with usage numbers, journal information, editorial workflow line, most read articles,
 * the latest announcement, and the full list of articles of the current issue.
 *
 * @uses $currentJournal Journal This journal
 * @uses $announcements array List of announcements
 * @uses $issue Issue Current issue
 * @uses $publishedSubmissions array Articles of the current issue, by section
 *
 * @hook Templates::Index::journal []
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$currentJournal->getLocalizedName()}

<div class="page_index_journal jm_home jm_sections_{$activeTheme->getOption('sectionStyle')|escape}">

	{call_hook name="Templates::Index::journal"}

	{assign var="jmCover" value=null}
	{if $issue}
		{assign var="jmStats" value=$activeTheme->getIssueStats($publishedSubmissions)}
		{if $activeTheme->getOption('showHeroCover')}
			{assign var="jmCover" value=$issue->getLocalizedCoverImageUrl()}
		{/if}
	{/if}
	{assign var="jmIssn" value=$currentJournal->getData('onlineIssn')|default:$currentJournal->getData('printIssn')}
	{assign var="jmTagline" value=$activeTheme->getLocalizedText('heroTagline')}

	{* The buttons sit under the usage numbers; without them, under the cover (or the lead when the cover is beside) *}
	{capture assign="jmHeroActions"}
		<p class="jm_hero_actions">
			<a class="jm_btn jm_btn_primary" href="{url page="issue" op="current"}">{translate key="plugins.themes.journalPulse.hero.currentIssue"}</a>
			<a class="jm_btn jm_btn_ghost" href="{url page="about" op="submissions"}">{translate key="plugins.themes.journalPulse.hero.forAuthors"}</a>
		</p>
	{/capture}
	{assign var="jmShowStats" value=false}
	{if $issue && $activeTheme->getOption('showHeroStats')}
		{assign var="jmShowStats" value=true}
	{/if}
	{capture assign="jmHeroCover"}
		{if $jmCover}
			{capture assign="jmCoverAlt"}{translate key="issue.viewIssueIdentification" identification=$issue->getIssueIdentification()}{/capture}
			<a class="jm_hero_cover{if $activeTheme->getOption('heroCoverSize') == 'large'} jm_hero_cover_large{/if}" href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
				<img src="{$jmCover|escape}" alt="{$issue->getLocalizedCoverImageAltText()|default:$jmCoverAlt|escape}">
			</a>
		{/if}
	{/capture}
	{capture assign="jmHeroStats"}
		{if $jmShowStats}
			<div class="jm_hero_stats">
				<ul class="jm_stats">
					<li>
						<span class="jm_stat_value">{$jmStats.views|escape}</span>
						<span class="jm_stat_label">{translate key="plugins.themes.journalPulse.stats.views"} · {$issue->getIssueIdentification()|escape}</span>
					</li>
					<li>
						<span class="jm_stat_value jm_accent">{$jmStats.pdf|escape}</span>
						<span class="jm_stat_label">{translate key="plugins.themes.journalPulse.stats.pdf"}</span>
					</li>
					<li>
						<span class="jm_stat_value">{$jmStats.count|escape}</span>
						<span class="jm_stat_label">{translate key="plugins.themes.journalPulse.stats.articles"}</span>
					</li>
					{if $jmStats.pages}
						<li>
							<span class="jm_stat_value">{$jmStats.pages|escape}</span>
							<span class="jm_stat_label">{translate key="plugins.themes.journalPulse.stats.pages"} ({$jmStats.firstPage|escape}–{$jmStats.lastPage|escape})</span>
						</li>
					{/if}
				</ul>
				<p class="jm_source">{translate key="plugins.themes.journalPulse.stats.source"}</p>
				{$jmHeroActions}
			</div>
		{/if}
	{/capture}
	{* Layout option: cover under the journal name with the usage numbers beside it, or the other way round *}
	{assign var="jmCoverBeside" value=false}
	{if $jmCover && $activeTheme->getOption('heroLayout') == 'coverBeside'}
		{assign var="jmCoverBeside" value=true}
	{/if}

	{* ---------- Hero: the only <h1> of the page ---------- *}
	<section class="jm_hero" aria-labelledby="jm-hero-title">
		<div class="jm_wrap jm_hero_grid">
			<div class="jm_hero_text">
				<p class="jm_eyebrow">
					{if $currentJournal->getData('publishingMode') == APP\journal\Journal::PUBLISHING_MODE_OPEN}{assign var="jmOaModel" value=$activeTheme->getOption('openAccessModel')}{translate key="plugins.themes.journalPulse.eyebrow.`$jmOaModel`"}{/if}
					{if $jmIssn}<span class="jm_mono">· ISSN {$jmIssn|escape}</span>{/if}
				</p>
				<h1 id="jm-hero-title">
					{$currentJournal->getLocalizedName()|escape}
					{if $jmTagline}<span class="jm_accent">{$jmTagline|escape}</span>{/if}
				</h1>
				{assign var="jmLead" value=$currentJournal->getLocalizedData('description')|strip_tags|trim}
				{if $jmLead}
					<p class="jm_lead">{$jmLead|truncate:320:"…":true}</p>
				{/if}
				{if $jmCoverBeside}{$jmHeroStats}{else}{$jmHeroCover}{/if}
				{if !$jmShowStats}{$jmHeroActions}{/if}
			</div>
			{if $jmCoverBeside}
				<div class="jm_hero_side">{$jmHeroCover}</div>
			{else}
				{$jmHeroStats}
			{/if}
		</div>
	</section>

	{if $highlights->count()}
		<div class="jm_wrap">
			{include file="frontend/components/highlights.tpl" highlights=$highlights}
		</div>
	{/if}

	{if $activeTheme && !$activeTheme->getOption('useHomepageImageAsHeader') && $homepageImage}
		<div class="jm_wrap">
			<div class="homepage_image">
				<img src="{$publicFilesDir}/{$homepageImage.uploadName|escape:"url"}"{if $homepageImage.altText} alt="{$homepageImage.altText|escape}"{/if}>
			</div>
		</div>
	{/if}

	{* ---------- Journal information, edited in Settings > Website > Appearance > Theme ---------- *}
	{if $activeTheme->getOption('showJournalInfo')}
		{assign var="jmNote" value=$activeTheme->getLocalizedText('infoSubmissionNote')}
		{assign var="jmVideos" value=$activeTheme->getLocalizedText('infoVideoGuides')}
		{assign var="jmFiles" value=$activeTheme->getLocalizedText('infoDownloads')}
		<section class="jm_wrap jm_info" aria-labelledby="jm-info-title">
			<div class="jm_info_grid">
				<h2 id="jm-info-title">{translate key="plugins.themes.journalPulse.info.heading"}</h2>

				{* One sheet of facts in groups: title, identifiers, key figures, publication dates, indexing, people *}
				<div class="jm_info_sheet jm_editors_{$activeTheme->getOption('editorsLayout')|escape}">
					{foreach from=$activeTheme->getJournalInfo() key=jmGroup item=jmRows}
						<dl class="jm_info_group jm_info_{$jmGroup|escape}">
							{foreach from=$jmRows item=jmRow}
								<div class="jm_info_row jm_info_row_{$jmRow.label|regex_replace:'/^.*\./':''|escape}">
									<dt>{translate key=$jmRow.label}</dt>
									<dd>{if $jmGroup == 'figures'}<span class="jm_info_number">{$jmRow.figure|escape}</span> {$jmRow.unit|escape}{elseif $jmRow.html}{$jmRow.value|strip_unsafe_html}{else}{$jmRow.value|escape}{/if}</dd>
								</div>
							{/foreach}
						</dl>
					{/foreach}
				</div>

				<div class="jm_info_submit">
					<h3>{translate key="plugins.themes.journalPulse.info.onlineSubmissions"}</h3>
					{if $jmNote|strip_tags|trim || $jmFiles|strip_tags|trim}
						<div class="jm_info_note">
							{$jmNote|strip_unsafe_html}
							{if $jmFiles|strip_tags|trim}
								<div class="jm_info_files" role="group" aria-label="{translate|escape key="plugins.themes.journalPulse.info.downloads"}">{$jmFiles|strip_unsafe_html}</div>
							{/if}
						</div>
					{/if}
					{if $currentJournal->getData('disableSubmissions')}
						<p>{translate key="author.submit.notAccepting"}</p>
					{elseif $isUserLoggedIn}
						<p class="jm_info_buttons">
							<a class="jm_btn jm_btn_primary" href="{url page="submission"}">{translate key="user.login.registrationComplete.newSubmission"}</a>
							<a class="jm_btn jm_btn_ghost" href="{url page="submissions"}">{translate key="user.login.registrationComplete.manageSubmissions"}</a>
						</p>
					{else}
						<p class="jm_info_buttons">
							<a class="jm_btn jm_btn_primary" href="{url page="login"}">{translate key="plugins.themes.journalPulse.info.goToLogin"}</a>
							{if !$currentJournal->getData('disableUserReg')}
								<a class="jm_btn jm_btn_ghost" href="{url page="user" op="register"}">{translate key="plugins.themes.journalPulse.info.goToRegistration"}</a>
							{/if}
						</p>
						<p class="jm_info_fine">{translate key="plugins.themes.journalPulse.info.registrationRequired"}</p>
					{/if}
					{if $jmVideos|strip_tags|trim}
						<div class="jm_info_videos">
							<h3>{translate key="plugins.themes.journalPulse.info.videoGuides"}</h3>
							{$jmVideos|strip_unsafe_html}
						</div>
					{/if}
				</div>
			</div>
		</section>
	{/if}

	{* ---------- Editorial workflow line with the stage of the latest submission ---------- *}
	{if $activeTheme->getOption('showWorkflowStrip')}
		{assign var="jmStage" value=null}
		{if $activeTheme->getOption('showWorkflowCurrent')}
			{assign var="jmStage" value=$activeTheme->getCurrentStage()}
		{/if}
		<section class="jm_band jm_workflow" aria-labelledby="jm-workflow-title">
			<div class="jm_wrap">
				<div class="jm_band_head">
					<div>
						<p class="jm_eyebrow jm_eyebrow_muted">{translate key="plugins.themes.journalPulse.workflow.eyebrow"}</p>
						<h2 id="jm-workflow-title">{translate key="plugins.themes.journalPulse.workflow.title"}</h2>
					</div>
					<p class="jm_band_lead">{translate key="plugins.themes.journalPulse.workflow.lead"}</p>
				</div>

				{assign var="jmStageDays" value=$activeTheme->getStageDays()}
				<ol class="jm_flow{if $jmStage} jm_flow_tracked{/if}">
					{foreach from=['screening','review','revision','copyediting','proofreading'] key=jmIdx item=jmKey}
						{assign var="jmDays" value=$jmStageDays[$jmIdx]}
						<li style="flex-grow:{$jmDays}"{if $jmStage && $jmStage.index == $jmIdx} class="is_current" aria-current="step"{elseif $jmStage && $jmStage.index > $jmIdx} class="is_done"{/if}>
							<span class="jm_flow_bar"{if $jmStage && $jmStage.index == $jmIdx} style="--jm-p:{$jmStage.percent|intval}"{/if}>{if $jmStage && $jmStage.index == $jmIdx}<span class="jm_flow_fill" aria-hidden="true"></span><span class="jm_flow_dot" aria-hidden="true"></span>{/if}</span>
							<span class="jm_flow_name">{translate key="plugins.themes.journalPulse.workflow.`$jmKey`"}</span>
							<span class="jm_flow_term">{* Arabic counts days differently for 1, 2, 3-10 and 11 or more *}{if $jmDays == 1}{translate key="plugins.themes.journalPulse.workflow.termOneDay"}{elseif $jmDays == 2}{translate key="plugins.themes.journalPulse.workflow.termTwoDays"}{elseif $jmDays <= 10}{translate key="plugins.themes.journalPulse.workflow.termFewDays" days=$jmDays}{else}{translate key="plugins.themes.journalPulse.workflow.term" days=$jmDays}{/if}</span>
							{if $jmStage && $jmStage.index == $jmIdx}<span class="jm_flow_now">{if $jmStage.mine}{translate key="plugins.themes.journalPulse.workflow.currentMine"}{elseif $isUserLoggedIn}{translate key="plugins.themes.journalPulse.workflow.currentOther"}{else}{translate key="plugins.themes.journalPulse.workflow.current"}{/if}</span>
								<span class="jm_flow_progress" title="{translate|escape key="plugins.themes.journalPulse.workflow.progressHint" total=$jmStage.total}">{if $jmStage.over}{translate key="plugins.themes.journalPulse.workflow.progressOver" day=$jmStage.day total=$jmStage.total}{else}{translate key="plugins.themes.journalPulse.workflow.progress" day=$jmStage.day total=$jmStage.total percent=$jmStage.percent}{/if}</span>{/if}
						</li>
					{/foreach}
				</ol>
				{if $activeTheme->getOption('showWorkflowCurrent') && !$jmStage && $activeTheme->getWorkflowMarkerMode() == 'own_only'}
					<p class="jm_flow_hint">
						{if $isUserLoggedIn}{translate key="plugins.themes.journalPulse.workflow.hintNone"}{else}<a href="{url page="login"}">{translate key="plugins.themes.journalPulse.workflow.hintGuest"}</a>{/if}
					</p>
				{/if}
				<p class="jm_source">{translate key="plugins.themes.journalPulse.workflow.note"}</p>
			</div>
		</section>
	{/if}

	{* Journal Description (optional, as in the default theme), left out while it is empty *}
	{assign var="jmDescription" value=$currentContext->getLocalizedData('description')}
	{if $activeTheme && $activeTheme->getOption('showDescriptionInJournalIndex') && $jmDescription|strip_tags|trim}
		<section class="homepage_about jm_wrap jm_block">
			<a id="homepageAbout"></a>
			<h2>{translate key="about.aboutContext"}</h2>
			{$jmDescription}
		</section>
	{/if}

	{* ---------- Most read articles of the two latest issues ---------- *}
	{assign var="jmMostRead" value=null}
	{if $activeTheme->getOption('showMostRead')}{assign var="jmMostRead" value=$activeTheme->getMostRead(3, 2)}{/if}
	{if $jmMostRead}
		<section class="jm_wrap jm_block jm_mostread" aria-labelledby="jm-mostread-title">
			<p class="jm_eyebrow jm_eyebrow_muted">{translate key="plugins.themes.journalPulse.mostRead.eyebrow"}</p>
			<h2 id="jm-mostread-title">{translate key="plugins.themes.journalPulse.mostRead.title"}</h2>
			<ol class="jm_mostread_list">
				{foreach from=$jmMostRead item=jmItem name=jmMost}
					<li>
						<span class="jm_rank">{$smarty.foreach.jmMost.iteration}</span>
						<h3><a href="{$jmItem.url|escape}">{$jmItem.title|escape}</a></h3>
						{if $jmItem.authors}<p class="jm_mostread_authors">{$jmItem.authors|escape}</p>{/if}
						<p class="jm_mostread_numbers">
							<span><strong>{$jmItem.views|escape}</strong> {translate key="plugins.themes.journalPulse.list.views"}</span>
							{if $jmItem.pdfUrl}<a href="{$jmItem.pdfUrl|escape}">{translate key="plugins.themes.journalPulse.list.viewPdf"} ({$jmItem.pdf|escape})<span class="jm_screen_reader">: {$jmItem.title|escape}</span></a>{/if}
						</p>
					</li>
				{/foreach}
			</ol>
		</section>
	{/if}

	{* ---------- Published articles per section ("specialty") ---------- *}
	{if $activeTheme->getOption('showSpecialtyCounts')}
		{assign var="jmSpecialty" value=$activeTheme->getSectionCounts()}
		{if $jmSpecialty.total}
			<section class="jm_band jm_specialty" aria-labelledby="jm-specialty-title">
				<div class="jm_wrap">
					<p class="jm_eyebrow jm_eyebrow_muted">{translate key="plugins.themes.journalPulse.specialty.total" total=$jmSpecialty.total}</p>
					<h2 id="jm-specialty-title">{translate key="plugins.themes.journalPulse.specialty.title"}</h2>
					<ul class="jm_specialty_list">
						{foreach from=$jmSpecialty.sections item=jmSection}
							<li>
								<span class="jm_specialty_name">{$jmSection.title|escape}</span>
								<span class="jm_specialty_num"><strong>{$jmSection.count}</strong> ({$jmSection.percent}%)</span>
								<span class="jm_specialty_bar" style="--jm-p:{$jmSection.percent}" aria-hidden="true"></span>
							</li>
						{/foreach}
					</ul>
				</div>
			</section>
		{/if}
	{/if}

	{* ---------- Latest announcement as a call-to-action band ---------- *}
	{if $activeTheme->getOption('showAnnouncementBand') && $numAnnouncementsHomepage && $announcements|@count}
		{foreach from=$announcements item=jmAnnouncement name=jmAnn}
			{if $smarty.foreach.jmAnn.first}
				<section class="jm_band jm_band_dark jm_cta_band" aria-labelledby="jm-announcement-title">
					<a id="homepageAnnouncements"></a>
					<div class="jm_wrap jm_cta_grid">
						<div>
							<p class="jm_eyebrow jm_eyebrow_light">{translate key="announcement.announcements"} · {$jmAnnouncement->datePosted->format($dateFormatShort)}</p>
							<h2 id="jm-announcement-title">{$jmAnnouncement->getLocalizedData('title')|escape}</h2>
							<div class="jm_cta_text">{$jmAnnouncement->getLocalizedData('descriptionShort')|strip_unsafe_html}</div>
						</div>
						<p class="jm_cta_actions">
							<a class="jm_btn jm_btn_accent" href="{url page="about" op="submissions"}">{translate key="plugins.themes.journalPulse.hero.forAuthors"}</a>
							<a class="jm_btn jm_btn_light" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement" op="view" path=$jmAnnouncement->id}">{translate key="common.readMore"}</a>
						</p>
					</div>
				</section>
			{/if}
		{/foreach}
	{/if}

	{* ---------- Latest issue: every article with authors, DOI, views and PDF ---------- *}
	{if $issue && $activeTheme->getOption('showIssueArticles')}
		<section class="jm_wrap jm_block jm_issue current_issue" aria-labelledby="jm-issue-title">
			<a id="homepageIssue"></a>
			<p class="jm_eyebrow jm_eyebrow_muted">{translate key="journal.currentIssue"} · {$issue->getIssueIdentification()|escape}{if $issue->getDatePublished()} · <time datetime="{$issue->getDatePublished()|date_format:"%Y-%m-%d"}">{$issue->getDatePublished()|date_format:$dateFormatShort}</time>{/if}</p>
			<h2 id="jm-issue-title">{translate key="plugins.themes.journalPulse.list.title"}</h2>

			{assign var="jmN" value=0}
			<ol class="jm_articles">
				{foreach from=$publishedSubmissions item=section}
					{foreach from=$section.articles item=article}
						{assign var="jmN" value=$jmN+1}
						{assign var="publication" value=$article->getCurrentPublication()}
						{assign var="articlePath" value=$publication->getData('urlPath')|default:$article->getId()}
						{assign var="jmId" value=$article->getId()}
						{assign var="jmRow" value=$jmStats.articles[$jmId]}
						{assign var="jmDoi" value=$publication->getData('doiObject')}
						<li class="jm_article">
							<article class="jm_article_row">
								<span class="jm_article_num" aria-hidden="true">{if $jmN < 10}0{/if}{$jmN}</span>
								{assign var="jmArticleCover" value=$publication->getLocalizedData('coverImage')}
								{if $jmArticleCover && $activeTheme->getOption('showArticleCovers')}
									<a class="jm_article_cover" href="{url page="article" op="view" path=$articlePath}" tabindex="-1" aria-hidden="true">
										<img src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}" alt="" loading="lazy">
									</a>
								{/if}
								<div class="jm_article_main">
									<h3 class="jm_article_title">
										<a href="{url page="article" op="view" path=$articlePath}">{$publication->getLocalizedTitle(null, 'html')|strip_unsafe_html}</a>
									</h3>
									{if (!$section.hideAuthor && $publication->getData('hideAuthor') == APP\submission\Submission::AUTHOR_TOC_DEFAULT) || $publication->getData('hideAuthor') == APP\submission\Submission::AUTHOR_TOC_SHOW}
										<p class="jm_article_authors">{$publication->getAuthorString($authorUserGroups)|escape}</p>
									{/if}
									{if $jmDoi}
										{assign var="jmDoiUrl" value=$jmDoi->getData('resolvingUrl')}
										<p class="jm_article_doi jm_mono">DOI: <a href="{$jmDoiUrl|escape}">{$jmDoiUrl|escape}</a></p>
									{/if}
								</div>
								<div class="jm_article_views">
									<span class="jm_article_views_value">{$jmRow.views|escape}</span>
									<span class="jm_article_views_label">{translate key="plugins.themes.journalPulse.list.views"}</span>
								</div>
								{foreach from=$publication->getData('galleys') item=galley}
									{if $galley->isPdfGalley()}
										{assign var="jmPdfPath" value=$articlePath|to_array:$galley->getBestGalleyId()}
										<a class="jm_article_pdf" href="{url page="article" op="view" path=$jmPdfPath}">{translate key="plugins.themes.journalPulse.list.viewPdf"}<span class="jm_screen_reader">: {$publication->getLocalizedTitle(null, 'text')|escape}</span></a>
										{break}
									{/if}
								{/foreach}
							</article>
						</li>
					{/foreach}
				{/foreach}
			</ol>

			<p class="jm_issue_links">
				<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}" class="jm_link_arrow">{translate key="plugins.themes.journalPulse.hero.currentIssue"}: {$issue->getIssueIdentification()|escape}</a>
				<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive"}" class="jm_link_arrow">{translate key="journal.viewAllIssues"}</a>
			</p>
		</section>
	{/if}

	{* Additional Homepage Content *}
	{if $additionalHomeContent}
		<div class="additional_content jm_wrap jm_block">
			{$additionalHomeContent}
		</div>
	{/if}
</div><!-- .page -->

{include file="frontend/components/footer.tpl"}
