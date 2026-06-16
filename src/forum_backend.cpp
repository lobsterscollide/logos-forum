#include "forum_backend.h"

// Stub backend — IPC interface is defined; real delivery goes through
// forum_app → forum_comms → logos-delivery (not yet wired).
// This backend operates standalone so the UI is testable in Basecamp
// without the backend modules present.

ForumBackend::ForumBackend()
{
    // V1: one default forum. Users start subscribed to "Logos Forum".
    // In the wired version, forum_app initialises this and the backend
    // reflects state received over IPC rather than managing it locally.
    setForumName(QStringLiteral("Logos Forum"));
}

void ForumBackend::publishPost(const QString &topic, const QString &content)
{
    // TODO (wired): modules().forum_app.publishPost(forumName(), topic, content)
    //
    // Stub: deliver locally so the UI works end-to-end without network.
    // Note: in production, sender identity is the author's public key —
    // currently empty until logos-delivery assigns one.
    appendPost(forumName(), topic, content, identity());
}

void ForumBackend::subscribeTopic(const QString &topic)
{
    if (subscribedTopics().contains(topic))
        return;

    QStringList topics = subscribedTopics();
    topics.append(topic);
    setSubscribedTopics(topics);
    setStatus(QStringLiteral("Subscribed to %1").arg(topic));
}

void ForumBackend::unsubscribeTopic(const QString &topic)
{
    QStringList topics = subscribedTopics();
    topics.removeAll(topic);
    setSubscribedTopics(topics);
    setStatus(QStringLiteral("Unsubscribed from %1").arg(topic));
}

void ForumBackend::appendPost(const QString &forum, const QString &topic,
                              const QString &content, const QString &sender)
{
    QVariantMap post;
    post[QStringLiteral("forum")]   = forum;
    post[QStringLiteral("topic")]   = topic;
    post[QStringLiteral("content")] = content;
    // sender is the author's public key in production; empty string in stub
    post[QStringLiteral("sender")]  = sender.isEmpty() ? QStringLiteral("anonymous") : sender;

    QVariantList current = posts();
    current.prepend(post);
    // Ephemeral V1 — no storage layer; cap in-memory list at 200 posts
    if (current.size() > 200)
        current.resize(200);
    setPosts(current);
    setStatus(QStringLiteral("New post in %1 › %2").arg(forum, topic));
}
